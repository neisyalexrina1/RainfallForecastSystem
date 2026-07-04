package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.WatchedStation;
import java.util.List;

public class WatchedStationDAO extends BaseDAO {

    public List<WatchedStation> getWatchedStationsByUser(int userId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                "SELECT w FROM WatchedStation w " +
                "WHERE w.userID = :userId AND w.isActive = true " +
                "ORDER BY w.addedAt DESC", WatchedStation.class)
                .setParameter("userId", userId)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public boolean toggleWatch(int userId, int stationId) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            // Check if exists
            List<WatchedStation> existing = em.createQuery(
                "SELECT w FROM WatchedStation w WHERE w.userID = :u AND w.stationID = :s", WatchedStation.class)
                .setParameter("u", userId)
                .setParameter("s", stationId)
                .getResultList();
            
            boolean finalState = false;
            if (existing.isEmpty()) {
                WatchedStation w = new WatchedStation();
                w.setUserID(userId);
                w.setStationID(stationId);
                w.setActive(true);
                w.setAddedAt(new java.sql.Timestamp(System.currentTimeMillis()));
                em.persist(w);
                finalState = true;
            } else {
                WatchedStation w = existing.get(0);
                finalState = !w.isActive();
                w.setActive(finalState);
                em.merge(w);
            }
            tx.commit();
            return finalState; // returns true if now watched, false if unwatched
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }
}
