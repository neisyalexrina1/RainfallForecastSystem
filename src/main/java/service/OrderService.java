package service;

import model.Order;
import java.util.List;

public interface OrderService {
    boolean createOrder(int userId, double amount, String status, String transactionCode);

    boolean updateOrderStatusByTransactionCode(String transactionCode, String status);

    List<Order> getAllOrders();

    List<Order> getFilteredOrders(String status);

    // VNPay payment methods
    boolean createPendingOrder(int userId, double amount, int packageId, String paymentReference);

    Order getOrderByReference(String reference);

    /** Trả về: "success", "already_completed", "not_found", "error" */
    String confirmOrderByReference(String reference);

    // VNPay payment with voucher
    boolean createPendingOrder(int userId, double amount, int packageId,
                               String paymentReference, String voucherCode, Double originalAmount);

    void updateOrder(Order order);

    Order getOrderById(int orderId);

    boolean deleteOrder(int orderId);
}
