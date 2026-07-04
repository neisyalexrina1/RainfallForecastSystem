"""
AI Engine — Flask application for rainfall forecasting.
Endpoints:
  POST /forecast       — Prophet time-series forecast with confidence intervals
  POST /anomaly-detect — Detect anomalous months
  POST /model-info     — Return model diagnostics
"""

import json
import warnings
from datetime import datetime

import pandas as pd
import numpy as np
from flask import Flask, jsonify, request
from prophet import Prophet

warnings.filterwarnings("ignore")

app = Flask(__name__)


# ─────────────────────────────────────────────────────────────
# Helper: build DataFrame from SQL Server via JDBC-less approach
# (Java calls this via HTTP; data is fetched from DB by Java first
#  and passed as a JSON payload, OR we can read from the DB directly
#  using pyodbc if available)
# ─────────────────────────────────────────────────────────────

def _build_monthly_df(records):
    """
    records: list of {"date": "YYYY-MM-DD", "rainfall_mm": float}
    Returns a monthly-aggregated DataFrame with columns [ds, y]
    """
    df = pd.DataFrame(records)
    df["ds"] = pd.to_datetime(df["date"])
    df = df.rename(columns={"rainfall_mm": "y"})
    df = df[["ds", "y"]].dropna()

    monthly = (
        df.set_index("ds")
        .resample("MS")
        .agg(y=("y", "sum"), valid_days=("y", "count"))
        .reset_index()
    )
    return monthly


def _risk_label(mm):
    if mm > 350:
        return "Nguy cơ ngập lũ nghiêm trọng"
    elif mm > 200:
        return "Nguy cơ ngập"
    elif mm > 120:
        return "Mưa lớn"
    elif mm < 30:
        return "Hạn hán nhẹ"
    else:
        return "Bình thường"


def _prophet_explanation(model, forecast_row):
    """Extract component contributions for explainability."""
    explanations = {}
    for col in ["trend", "yearly", "weekly", "multiplicative_terms"]:
        if col in forecast_row:
            val = float(forecast_row[col])
            if abs(val) > 0.1:
                explanations[col] = round(val, 1)
    return explanations


# ─────────────────────────────────────────────────────────────
# /forecast — Main forecasting endpoint
# ─────────────────────────────────────────────────────────────

@app.route("/forecast", methods=["POST"])
def forecast():
    try:
        payload = request.get_json(force=True)
        records = payload.get("records", [])          # list of {date, rainfall_mm}
        station_name = payload.get("station_name", "Unknown")
        target_start_month = payload.get("target_start_month")
        target_end_month = payload.get("target_end_month")

        # Extract records provided in payload by Java
        if not records or len(records) < 1: 
            return jsonify({"status": "error", "message": "Not enough data records provided in payload"}), 400

        df = _build_monthly_df(records)
        print("====== DEBUG DF ======")
        print(df)
        print("======================")

        # Handle short dataset gracefully
        if len(df) < 2:
            # Fallback for short custom date ranges (e.g. 7 days): Return the average of the provided records
            raw_df = pd.DataFrame(records)
            rain = max(0, round(float(raw_df["rainfall_mm"].mean()), 1)) if not raw_df.empty else 0.0
            
            # If start and end are provided, generate a row for each month in the range
            from datetime import datetime
            start_dt = pd.to_datetime(target_start_month + "-01") if target_start_month else pd.to_datetime(datetime.today().strftime('%Y-%m') + "-01")
            end_dt = pd.to_datetime(target_end_month + "-01") if target_end_month else start_dt
            if start_dt > end_dt:
                start_dt, end_dt = end_dt, start_dt
            future_dates = pd.date_range(start=start_dt, end=end_dt, freq='MS')
            
            forecasts = []
            for dt in future_dates:
                 forecasts.append({
                    "month": dt.strftime("%Y-%m"),
                    "predicted_rain_mm": rain,
                    "lower_bound": max(0, rain - 10.0),
                    "upper_bound": rain + 10.0,
                    "risk_level": _risk_label(rain),
                    "explanation": {"note": "Based on average of short-term data"}
                 })
            
            return jsonify({
                "status": "success",
                "data_source": "short_term_average",
                "station": station_name,
                "forecasts": forecasts
            })

        # Log-transform to stabilize variance (using log1p to handle 0mm properly)
        df_log = df.copy()
        df_log["y"] = np.log1p(df_log["y"])

        # Train Prophet with advanced parameters from user's model
        model = Prophet(
            growth='linear',
            yearly_seasonality=True,
            weekly_seasonality=False,
            daily_seasonality=False,
            seasonality_mode='multiplicative',
            changepoint_prior_scale=0.1,
            seasonality_prior_scale=10,
            uncertainty_samples=200
        )
        model.fit(df_log)

        # Determine forecast periods
        if target_start_month and target_end_month:
            start_dt = pd.to_datetime(target_start_month + "-01")
            end_dt = pd.to_datetime(target_end_month + "-01")
            if start_dt > end_dt:
                start_dt, end_dt = end_dt, start_dt
        elif target_start_month:
            start_dt = pd.to_datetime(target_start_month + "-01")
            end_dt = start_dt
        else:
            last_dt = df["ds"].max()
            start_dt = last_dt + pd.DateOffset(months=1)
            end_dt = last_dt + pd.DateOffset(months=12)

        future_dates = pd.date_range(start=start_dt, end=end_dt, freq='MS')
        future = pd.DataFrame({'ds': future_dates})
        fc = model.predict(future)

        results = []
        last_history_dt = df["ds"].max()
        
        for _, row in fc.iterrows():
            month_str = row["ds"].strftime("%Y-%m")
            month_dt = row["ds"]
            
            # Check if this month is in our historical data
            historical_match = df[df["ds"].dt.strftime("%Y-%m") == month_str]
            
            # Always use Prophet prediction, even for past historical months, 
            # so the user can compare AI's predicted values against their actual data CSV uploaded.
            rain = max(0, round(float(np.expm1(row["yhat"])), 1))
            lo   = max(0, round(float(np.expm1(row["yhat_lower"])), 1))
            hi   = max(0, round(float(np.expm1(row["yhat_upper"])), 1))
            expl = _prophet_explanation(model, row)
            
            if not historical_match.empty:
                expl["note"] = "Prophet Hindcast (Dự báo quá khứ)"

            results.append({
                "month": month_str,
                "predicted_rain_mm": rain,
                "lower_bound": lo,
                "upper_bound": hi,
                "risk_level": _risk_label(rain),
                "explanation": expl
            })

        return jsonify({
            "status": "success",
            "data_source": "forecast",
            "station": station_name,
            "model": "Prophet + yearly seasonality",
            "training_months": len(df),
            "forecasts": results
        })

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ─────────────────────────────────────────────────────────────
# /anomaly-detect — Find historically anomalous months
# ─────────────────────────────────────────────────────────────

@app.route("/anomaly-detect", methods=["POST"])
def anomaly_detect():
    try:
        payload = request.get_json(force=True)
        records = payload.get("records", [])
        station_name = payload.get("station_name", "Unknown")

        if not records or len(records) < 6:
            return jsonify({"status": "error", "message": "Need at least 6 months of data in payload"}), 400
        
        df = _build_monthly_df(records)
        mean = df["y"].mean()
        std  = df["y"].std()

        anomalies = []
        for _, row in df.iterrows():
            z = (row["y"] - mean) / std if std > 0 else 0
            if abs(z) > 1.5:
                anomalies.append({
                    "month": row["ds"].strftime("%Y-%m"),
                    "rainfall_mm": round(float(row["y"]), 1),
                    "z_score": round(z, 2),
                    "direction": "above_normal" if z > 0 else "below_normal"
                })

        return jsonify({
            "status": "success",
            "station": station_name,
            "mean_mm": round(mean, 1),
            "std_mm": round(std, 1),
            "anomalies": anomalies
        })

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


# ─────────────────────────────────────────────────────────────
# /model-info — Diagnostic endpoint
# ─────────────────────────────────────────────────────────────

@app.route("/model-info", methods=["POST"])
def model_info():
    try:
        payload  = request.get_json(force=True)
        records  = payload.get("records", [])
        station_name = payload.get("station_name", "Unknown")

        if not records or len(records) < 2:
            return jsonify({"status": "error", "message": "Not enough data records provided in payload"}), 400

        df = _build_monthly_df(records)

        if len(df) == 0:
            return jsonify({"status": "error", "message": "No data available"}), 400
        return jsonify({
            "status": "success",
            "station": station_name,
            "training_months": len(df),
            "date_range": {
                "from": df["ds"].min().strftime("%Y-%m") if len(df) > 0 else None,
                "to":   df["ds"].max().strftime("%Y-%m") if len(df) > 0 else None
            },
            "mean_monthly_mm": round(float(df["y"].mean()), 1) if len(df) > 0 else 0,
            "max_monthly_mm":  round(float(df["y"].max()), 1)  if len(df) > 0 else 0,
            "min_monthly_mm":  round(float(df["y"].min()), 1)  if len(df) > 0 else 0,
            "model_type": "Prophet (Meta/Facebook) with yearly seasonality"
        })

    except Exception as e:
        return jsonify({"status": "error", "message": str(e)}), 500


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok", "engine": "ai_engine", "version": "2.0"})


if __name__ == "__main__":
    print("[ai_engine] Starting Flask on port 5001...")
    app.run(host="0.0.0.0", port=5001, debug=False)
