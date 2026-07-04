package service;

import dao.VoucherDAO;
import model.Voucher;
import java.util.List;

public class VoucherServiceImpl implements VoucherService {

    private final VoucherDAO voucherDAO;

    public VoucherServiceImpl() {
        this.voucherDAO = new VoucherDAO();
    }

    @Override
    public Voucher validateVoucher(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        Voucher v = voucherDAO.findByCode(code.trim());
        if (v == null) return null;
        if (!v.isValid()) return null;
        return v;
    }

    @Override
    public String getValidationError(String code) {
        if (code == null || code.trim().isEmpty()) return "Vui lòng nhập mã giảm giá.";
        Voucher v = voucherDAO.findByCode(code.trim());
        if (v == null) return "Mã giảm giá không tồn tại.";
        String reason = v.getInvalidReason();
        if (reason != null) return reason;
        return null; // valid
    }

    @Override
    public double applyDiscount(double originalAmount, int discountPct) {
        double discount = originalAmount * discountPct / 100.0;
        return Math.max(originalAmount - discount, 0);
    }

    @Override
    public List<Voucher> getAllVouchers() {
        return voucherDAO.getAll();
    }

    @Override
    public boolean createVoucher(Voucher voucher) {
        if (voucher.getCode() == null || voucher.getCode().trim().isEmpty())
            throw new ValidationException("Mã voucher không được để trống.");
        if (voucher.getDiscountPct() < 1 || voucher.getDiscountPct() > 100)
            throw new ValidationException("Phần trăm giảm giá phải từ 1-100.");
        // Check duplicate
        Voucher existing = voucherDAO.findByCode(voucher.getCode().trim());
        if (existing != null)
            throw new ValidationException("Mã voucher '" + voucher.getCode() + "' đã tồn tại.");
        return voucherDAO.save(voucher);
    }

    @Override
    public boolean updateVoucher(Voucher voucher) {
        return voucherDAO.update(voucher);
    }

    @Override
    public boolean deleteVoucher(int voucherId) {
        return voucherDAO.delete(voucherId);
    }

    @Override
    public Voucher findById(int voucherId) {
        return voucherDAO.findById(voucherId);
    }

    @Override
    public boolean incrementUsage(String code) {
        return voucherDAO.incrementUsedCount(code);
    }
}
