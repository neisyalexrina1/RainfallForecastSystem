package service;

import model.Voucher;
import java.util.List;

public interface VoucherService {

    /** Validate voucher code, return the Voucher if valid, null if not */
    Voucher validateVoucher(String code);

    /** Get validation error message (null if valid) */
    String getValidationError(String code);

    /** Calculate discounted amount */
    double applyDiscount(double originalAmount, int discountPct);

    /** Get all vouchers */
    List<Voucher> getAllVouchers();

    /** Save new voucher */
    boolean createVoucher(Voucher voucher);

    /** Update existing voucher */
    boolean updateVoucher(Voucher voucher);

    /** Delete voucher */
    boolean deleteVoucher(int voucherId);

    /** Find by ID */
    Voucher findById(int voucherId);

    /** Increment usage count after payment confirmed */
    boolean incrementUsage(String code);
}
