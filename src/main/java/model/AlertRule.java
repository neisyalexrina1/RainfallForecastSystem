package model;

import jakarta.persistence.*;
import java.sql.Timestamp;

/**
 * AlertRule — User-defined rainfall threshold notification.
 *
 * DB Table:
 *   CREATE TABLE AlertRules (
 *       AlertID     INT IDENTITY PRIMARY KEY,
 *       UserID      INT NOT NULL REFERENCES Users(UserID),
 *       StationID   INT NOT NULL REFERENCES Stations(StationID),
 *       ThresholdMM DECIMAL(8,2) NOT NULL,
 *       Condition   VARCHAR(2) NOT NULL CHECK (Condition IN ('>', '<')),
 *       IsActive    BIT DEFAULT 1,
 *       CreatedAt   DATETIME DEFAULT GETDATE()
 *   );
 */
@Entity
@Table(name = "AlertRules")
public class AlertRule {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "AlertID")
    private int alertID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "StationID", nullable = false)
    private int stationID;

    @Column(name = "ThresholdMM", nullable = false)
    private double thresholdMM;

    /** Either ">" (above threshold) or "<" (below threshold) */
    @Column(name = "Condition", nullable = false, length = 2)
    private String condition;

    @Column(name = "IsActive")
    private boolean active = true;

    @Column(name = "CreatedAt")
    private Timestamp createdAt;

    public AlertRule() {}

    // ── Getters / Setters ────────────────────────────────────────────────────

    public int getAlertID()                 { return alertID; }
    public void setAlertID(int v)           { this.alertID = v; }

    public int getUserID()                  { return userID; }
    public void setUserID(int v)            { this.userID = v; }

    public int getStationID()               { return stationID; }
    public void setStationID(int v)         { this.stationID = v; }

    public double getThresholdMM()          { return thresholdMM; }
    public void setThresholdMM(double v)    { this.thresholdMM = v; }

    public String getCondition()            { return condition; }
    public void setCondition(String v)      { this.condition = v; }

    public boolean isActive()               { return active; }
    public void setActive(boolean v)        { this.active = v; }

    public Timestamp getCreatedAt()         { return createdAt; }
    public void setCreatedAt(Timestamp v)   { this.createdAt = v; }
}
