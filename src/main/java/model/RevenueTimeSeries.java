package model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.sql.Date;

@Entity
@Table(name = "RevenueTimeSeries")
public class RevenueTimeSeries {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "RevenueID")
    private int revenueID;

    @Column(name = "RevenueMonth", nullable = false, unique = true)
    private Date revenueMonth;

    @Column(name = "TotalRevenue", precision = 15, scale = 2)
    private BigDecimal totalRevenue = BigDecimal.ZERO;

    @Column(name = "NewSubscribers")
    private int newSubscribers = 0;

    @Column(name = "Churned")
    private int churned = 0;

    public RevenueTimeSeries() {
    }

    public int getRevenueID() {
        return revenueID;
    }

    public Date getRevenueMonth() {
        return revenueMonth;
    }

    public void setRevenueMonth(Date revenueMonth) {
        this.revenueMonth = revenueMonth;
    }

    public BigDecimal getTotalRevenue() {
        return totalRevenue;
    }

    public void setTotalRevenue(BigDecimal totalRevenue) {
        this.totalRevenue = totalRevenue;
    }

    public int getNewSubscribers() {
        return newSubscribers;
    }

    public void setNewSubscribers(int newSubscribers) {
        this.newSubscribers = newSubscribers;
    }

    public int getChurned() {
        return churned;
    }

    public void setChurned(int churned) {
        this.churned = churned;
    }

    public String getMonthLabel() {
        if (revenueMonth == null)
            return "";
        return revenueMonth.toLocalDate().getYear() + "-"
                + String.format("%02d", revenueMonth.toLocalDate().getMonthValue());
    }
}
