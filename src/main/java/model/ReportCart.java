package model;

import jakarta.persistence.*;
import java.sql.Date;
import java.sql.Timestamp;

@Entity
@Table(name = "ReportCart")
public class ReportCart {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "CartID")
    private int cartID;

    @Column(name = "UserID", nullable = false)
    private int userID;

    @Column(name = "StationID", nullable = false)
    private int stationID;

    @Column(name = "FromDate", nullable = false)
    private Date fromDate;

    @Column(name = "ToDate", nullable = false)
    private Date toDate;

    @Column(name = "AddedAt", insertable = false, updatable = false)
    private Timestamp addedAt;

    @Column(name = "IsAbandoned")
    private boolean abandoned = false;

    // Display helpers
    @Transient
    private String stationName;
    @Transient
    private String region;

    public ReportCart() {
    }

    public int getCartID() {
        return cartID;
    }

    public void setCartID(int cartID) {
        this.cartID = cartID;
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

    public Date getFromDate() {
        return fromDate;
    }

    public void setFromDate(Date fromDate) {
        this.fromDate = fromDate;
    }

    public Date getToDate() {
        return toDate;
    }

    public void setToDate(Date toDate) {
        this.toDate = toDate;
    }

    public Timestamp getAddedAt() {
        return addedAt;
    }

    public boolean isAbandoned() {
        return abandoned;
    }

    public void setAbandoned(boolean abandoned) {
        this.abandoned = abandoned;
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
