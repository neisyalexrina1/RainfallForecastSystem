package service;

import dao.AlertRuleDAO;
import dao.UserDAO;
import model.AlertRule;
import model.ForecastLog;
import model.User;

import java.util.List;
import java.util.logging.Logger;

/**
 * AlertNotificationService — Checks active alert rules against a new ForecastLog
 * and sends email notifications to affected users.
 *
 * Call checkAndNotify(log) immediately after a ForecastLog is persisted.
 */
public class AlertNotificationService {

    private static final Logger log = Logger.getLogger(AlertNotificationService.class.getName());

    private final AlertRuleDAO  alertDAO  = new AlertRuleDAO();
    private final UserDAO       userDAO   = new UserDAO();
    private final EmailService  emailSvc  = new EmailService();

    /**
     * Check all active alert rules for the forecast's station and notify users
     * whose thresholds are triggered by the predicted rainfall value.
     */
    public void checkAndNotify(ForecastLog forecast) {
        if (forecast == null) return;

        int    stationId      = forecast.getStationID();
        double predictedRain  = forecast.getPredictedRainfall();
        String forecastMonth  = forecast.getForecastMonth();

        List<AlertRule> rules = alertDAO.getActiveByStation(stationId);
        if (rules.isEmpty()) return;

        for (AlertRule rule : rules) {
            boolean triggered = isTriggered(rule, predictedRain);
            if (!triggered) continue;

            try {
                User user = userDAO.findById(rule.getUserID());
                if (user == null || user.getEmail() == null) continue;

                emailSvc.sendRainfallAlert(
                        user.getEmail(),
                        user.getUsername(),
                        stationId,
                        forecastMonth,
                        predictedRain,
                        rule.getCondition(),
                        rule.getThresholdMM()
                );
                log.info("[AlertService] Sent alert to " + user.getUsername()
                        + " for station " + stationId
                        + " — predicted=" + predictedRain + "mm, rule=" + rule.getCondition() + rule.getThresholdMM());
            } catch (Exception ex) {
                log.warning("[AlertService] Failed to send alert: " + ex.getMessage());
            }
        }
    }

    private boolean isTriggered(AlertRule rule, double value) {
        if (">".equals(rule.getCondition())) {
            return value > rule.getThresholdMM();
        } else if ("<".equals(rule.getCondition())) {
            return value < rule.getThresholdMM();
        }
        return false;
    }
}
