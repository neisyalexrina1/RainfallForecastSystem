package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.TypedQuery;
import java.util.ArrayList;
import java.util.List;
import model.Voucher;

public class VoucherDAO extends BaseDAO {

    /**
     * Tìm voucher theo mã code (case-insensitive).
     */
    public Voucher findByCode(String code) {
        EntityManager em = getEntityManager();
        try {
            TypedQuery<Voucher> q = em.createQuery(
                    "SELECT v FROM Voucher v WHERE UPPER(v.code) = :code", Voucher.class);
            q.setParameter("code", code.toUpperCase().trim());
            List<Voucher> results = q.getResultList();
            return results.isEmpty() ? null : results.get(0);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } finally {
            em.close();
        }
    }

    /**
     * Lấy tất cả voucher (sắp xếp mới nhất trước).
     */
    public List<Voucher> getAll() {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery("SELECT v FROM Voucher v ORDER BY v.voucherID DESC", Voucher.class)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /**
     * Tạo voucher mới.
     */
    public boolean save(Voucher voucher) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(voucher);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    /**
     * Cập nhật voucher đã tồn tại.
     */
    public boolean update(Voucher voucher) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.merge(voucher);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    /**
     * Xoá voucher theo ID.
     */
    public boolean delete(int voucherId) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            Voucher v = em.find(Voucher.class, voucherId);
            if (v == null) return false;
            em.remove(v);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    /**
     * Tìm voucher theo ID.
     */
    public Voucher findById(int voucherId) {
        EntityManager em = getEntityManager();
        try {
            return em.find(Voucher.class, voucherId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } finally {
            em.close();
        }
    }

    /**
     * Tăng usedCount của voucher khi user sử dụng thành công.
     */
    public boolean incrementUsedCount(String code) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            TypedQuery<Voucher> q = em.createQuery(
                    "SELECT v FROM Voucher v WHERE UPPER(v.code) = :code", Voucher.class);
            q.setParameter("code", code.toUpperCase().trim());
            List<Voucher> results = q.getResultList();
            if (results.isEmpty()) return false;
            Voucher v = results.get(0);
            v.setUsedCount(v.getUsedCount() + 1);
            em.merge(v);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }
}
