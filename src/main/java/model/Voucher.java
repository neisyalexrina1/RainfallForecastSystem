package model;

import jakarta.persistence.*;
import java.sql.Date;
import java.sql.Timestamp;

@Entity
@Table(name = "Vouchers")
public class Voucher {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "VoucherID")
    private int voucherID;

    @Column(name = "Code", unique = true, nullable = false, length = 20)
    private String code;

    @Column(name = "DiscountPct", nullable = false)
    private int discountPct;

    @Column(name = "MaxUsage", nullable = false)
    private int maxUsage;

    @Column(name = "UsedCount", nullable = false)
    private int usedCount;

    @Column(name = "ExpiryDate", nullable = false)
    private Date expiryDate;

    @Column(name = "CreatedAt", insertable = false, updatable = false)
    private Timestamp createdAt;

    @Column(name = "Active", nullable = false)
    private boolean active;

    public Voucher() {
    }

    // ── Getters & Setters ──────────────────────────────────────────────

    public int getVoucherID() {
        return voucherID;
    }

    public void setVoucherID(int voucherID) {
        this.voucherID = voucherID;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public int getDiscountPct() {
        return discountPct;
    }

    public void setDiscountPct(int discountPct) {
        this.discountPct = discountPct;
    }

    public int getMaxUsage() {
        return maxUsage;
    }

    public void setMaxUsage(int maxUsage) {
        this.maxUsage = maxUsage;
    }

    public int getUsedCount() {
        return usedCount;
    }

    public void setUsedCount(int usedCount) {
        this.usedCount = usedCount;
    }

    public Date getExpiryDate() {
        return expiryDate;
    }

    public void setExpiryDate(Date expiryDate) {
        this.expiryDate = expiryDate;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }

    // ── Helper methods ─────────────────────────────────────────────────

    /**
     * Kiểm tra voucher còn hiệu lực (chưa hết hạn, chưa dùng hết, đang active)
     */
    public boolean isValid() {
        if (!active) return false;
        if (usedCount >= maxUsage) return false;
        if (expiryDate != null) {
            java.time.LocalDate exp = expiryDate.toLocalDate();
            java.time.LocalDate today = java.time.LocalDate.now();
            if (exp.isBefore(today)) return false;
        }
        return true;
    }

    /**
     * Trả về lý do voucher không hợp lệ
     */
    public String getInvalidReason() {
        if (!active) return "Mã giảm giá đã bị vô hiệu hoá.";
        if (usedCount >= maxUsage) return "Mã giảm giá đã hết lượt sử dụng.";
        if (expiryDate != null && expiryDate.before(new java.util.Date())) return "Mã giảm giá đã hết hạn.";
        return null;
    }
}
