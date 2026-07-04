package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.ReportCart;
import java.util.List;

public class ReportCartDAO extends BaseDAO {

    public void add(ReportCart cart) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(cart);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
            e.printStackTrace();
        } finally {
            em.close();
        }
    }

    public List<ReportCart> getActiveByUser(int userID) {
        EntityManager em = getEntityManager();
        try {
            List<ReportCart> list = em.createQuery(
                    "SELECT r FROM ReportCart r WHERE r.userID=:uid AND r.abandoned=false ORDER BY r.addedAt DESC",
                    ReportCart.class)
                    .setParameter("uid", userID)
                    .getResultList();
            StationDAO sd = new StationDAO();
            for (ReportCart rc : list) {
                var s = sd.getStationById(rc.getStationID());
                if (s != null) {
                    rc.setStationName(s.getStationName());
                    rc.setRegion(s.getRegion());
                }
            }
            return list;
        } finally {
            em.close();
        }
    }

    public void remove(int cartID) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            ReportCart rc = em.find(ReportCart.class, cartID);
            if (rc != null)
                em.remove(rc);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
        } finally {
            em.close();
        }
    }

    public void clearByUser(int userID) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.createQuery("DELETE FROM ReportCart r WHERE r.userID=:uid AND r.abandoned=false")
                    .setParameter("uid", userID).executeUpdate();
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
        } finally {
            em.close();
        }
    }

    public void markAbandoned(int userID) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.createQuery("UPDATE ReportCart r SET r.abandoned=true WHERE r.userID=:uid AND r.abandoned=false")
                    .setParameter("uid", userID).executeUpdate();
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
        } finally {
            em.close();
        }
    }

    public List<ReportCart> getAbandonedCarts() {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT r FROM ReportCart r WHERE r.abandoned=true ORDER BY r.addedAt DESC",
                    ReportCart.class).getResultList();
        } finally {
            em.close();
        }
    }

    public long countByUser(int userID) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT COUNT(r) FROM ReportCart r WHERE r.userID=:uid AND r.abandoned=false", Long.class)
                    .setParameter("uid", userID).getSingleResult();
        } finally {
            em.close();
        }
    }
}
