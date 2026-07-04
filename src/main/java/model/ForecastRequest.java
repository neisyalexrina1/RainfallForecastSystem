package model;

import jakarta.persistence.*;
import java.sql.Timestamp;

@Entity
@Table(name = "ForecastRequests")
public class ForecastRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "RequestID")
    private int requestID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "StationID", nullable = false)
    private int stationID;

    @Column(name = "FromDate")
    private java.sql.Date fromDate;

    @Column(name = "ToDate")
    private java.sql.Date toDate;

    @Column(name = "Status", nullable = false, length = 20)
    private String status = "PENDING";

    @Column(name = "RequestedAt", insertable = false, updatable = false)
    private Timestamp requestedAt;

    @Column(name = "ProcessedAt")
    private Timestamp processedAt;

    @Column(name = "DeliveredAt")
    private Timestamp deliveredAt;

    @Column(name = "ResultJSON", columnDefinition = "NVARCHAR(MAX)")
    private String resultJSON;

    @Column(name = "Notes", length = 500)
    private String notes;

    @Transient
    private String username;
    @Transient
    private String stationName;

    public ForecastRequest() {
    }

    public int getRequestID() {
        return requestID;
    }

    public void setRequestID(int requestID) {
        this.requestID = requestID;
    }

    public int getUserID() {
        return userID;
    }

    public void setUserID(int userID) {
        this.userID = userID;
    }

    public int getStationID() {
        return stationID;
    }

    public void setStationID(int stationID) {
        this.stationID = stationID;
    }

    public java.sql.Date getFromDate() {
        return fromDate;
    }

    public void setFromDate(java.sql.Date fromDate) {
        this.fromDate = fromDate;
    }

    public java.sql.Date getToDate() {
        return toDate;
    }

    public void setToDate(java.sql.Date toDate) {
        this.toDate = toDate;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getRequestedAt() {
        return requestedAt;
    }

    public Timestamp getProcessedAt() {
        return processedAt;
    }

    public void setProcessedAt(Timestamp processedAt) {
        this.processedAt = processedAt;
    }

    public Timestamp getDeliveredAt() {
        return deliveredAt;
    }

    public void setDeliveredAt(Timestamp deliveredAt) {
        this.deliveredAt = deliveredAt;
    }

    public String getResultJSON() {
        return resultJSON;
    }

    public void setResultJSON(String resultJSON) {
        this.resultJSON = resultJSON;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getStationName() {
        return stationName;
    }

    public void setStationName(String stationName) {
        this.stationName = stationName;
    }

    public boolean isResultReady() {
        return "READY".equals(status) || "DELIVERED".equals(status);
    }

    /** Java 11 compatible status advancement */
    public String nextStatus() {
        if ("PENDING".equals(status))
            return "PROCESSING";
        if ("PROCESSING".equals(status))
            return "READY";
        if ("READY".equals(status))
            return "DELIVERED";
        return status;
    }
}
