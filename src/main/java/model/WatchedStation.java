package model;

import jakarta.persistence.*;
import java.sql.Timestamp;

@Entity
@Table(name = "WatchedStations")
public class WatchedStation {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "WatchID")
    private int watchID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "StationID", nullable = false)
    private int stationID;

    @Column(name = "AddedAt", insertable = false, updatable = false)
    private Timestamp addedAt;

    @Column(name = "IsActive")
    private boolean isActive = true;

    // Transient fields for display
    @Transient
    private String stationName;
    @Transient
    private String region;

    public WatchedStation() {
    }

    public int getWatchID() {
        return watchID;
    }

    public void setWatchID(int watchID) {
        this.watchID = watchID;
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

    public Timestamp getAddedAt() {
        return addedAt;
    }

    public void setAddedAt(Timestamp addedAt) {
        this.addedAt = addedAt;
    }

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        isActive = active;
    }

    public String getStationName() {
        return stationName;
    }

    public void setStationName(String stationName) {
        this.stationName = stationName;
    }

    public String getRegion() {
        return region;
    }

    public void setRegion(String region) {
        this.region = region;
    }
}
