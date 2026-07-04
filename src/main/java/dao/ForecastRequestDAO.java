package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.ForecastRequest;
import java.sql.Timestamp;
import java.util.List;

public class ForecastRequestDAO extends BaseDAO {

    public void create(ForecastRequest req) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            em.persist(req);
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
            e.printStackTrace();
        } finally {
            em.close();
        }
    }

    public ForecastRequest findById(int requestID) {
        EntityManager em = getEntityManager();
        try {
            return em.find(ForecastRequest.class, requestID);
        } finally {
            em.close();
        }
    }

    public List<ForecastRequest> getByUser(int userID) {
        EntityManager em = getEntityManager();
        try {
            List<ForecastRequest> list = em.createQuery(
                    "SELECT r FROM ForecastRequest r WHERE r.userID=:uid ORDER BY r.requestedAt DESC",
                    ForecastRequest.class)
                    .setParameter("uid", userID).getResultList();
            enrich(list);
            return list;
        } finally {
            em.close();
        }
    }

    public List<ForecastRequest> getAll() {
        EntityManager em = getEntityManager();
        try {
            List<ForecastRequest> list = em.createQuery(
                    "SELECT r FROM ForecastRequest r ORDER BY r.requestedAt DESC",
                    ForecastRequest.class).getResultList();
            enrich(list);
            return list;
        } finally {
            em.close();
        }
    }

    public List<ForecastRequest> getQueue() {
        EntityManager em = getEntityManager();
        try {
            List<ForecastRequest> list = em.createQuery(
                    "SELECT r FROM ForecastRequest r WHERE r.status IN ('PENDING','PROCESSING') ORDER BY r.requestedAt ASC",
                    ForecastRequest.class).getResultList();
            enrich(list);
            return list;
        } finally {
            em.close();
        }
    }

    public void advanceStatus(int requestID, String resultJSON) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            ForecastRequest req = em.find(ForecastRequest.class, requestID);
            if (req != null) {
                String next = req.nextStatus();
                req.setStatus(next);
                Timestamp now = new Timestamp(System.currentTimeMillis());
                if ("PROCESSING".equals(next) || "READY".equals(next))
                    req.setProcessedAt(now);
                if ("DELIVERED".equals(next))
                    req.setDeliveredAt(now);
                if (resultJSON != null && !resultJSON.isBlank())
                    req.setResultJSON(resultJSON);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
            e.printStackTrace();
        } finally {
            em.close();
        }
    }

    public void cancel(int requestID, String reason) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            ForecastRequest req = em.find(ForecastRequest.class, requestID);
            if (req != null) {
                req.setStatus("CANCELLED");
                req.setNotes(reason);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
        } finally {
            em.close();
        }
    }

    public long countPending() {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT COUNT(r) FROM ForecastRequest r WHERE r.status='PENDING'", Long.class)
                    .getSingleResult();
        } finally {
            em.close();
        }
    }

    private void enrich(List<ForecastRequest> list) {
        StationDAO sd = new StationDAO();
        UserDAO ud = new UserDAO();
        for (ForecastRequest r : list) {
            var s = sd.getStationById(r.getStationID());
            if (s != null)
                r.setStationName(s.getStationName());
            var u = ud.getUserById(r.getUserID());
            if (u != null)
                r.setUsername(u.getUsername());
        }
    }
}
