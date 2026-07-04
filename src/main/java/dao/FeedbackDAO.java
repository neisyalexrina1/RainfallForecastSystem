package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.ForecastFeedback;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class FeedbackDAO extends BaseDAO {

    /** Insert a new feedback. Returns true on success. */
    public boolean save(ForecastFeedback fb) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            fb.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            em.persist(fb);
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

    /** Check if a user has already submitted feedback for a given forecast. */
    public boolean hasFeedback(int userId, int forecastId) {
        EntityManager em = getEntityManager();
        try {
            Long count = em.createQuery(
                    "SELECT COUNT(f) FROM ForecastFeedback f WHERE f.userID = :uid AND f.forecastID = :fid",
                    Long.class)
                    .setParameter("uid", userId)
                    .setParameter("fid", forecastId)
                    .getSingleResult();
            return count != null && count > 0;
        } catch (Exception e) {
            return false;
        } finally {
            em.close();
        }
    }

    /** Get average rating for a specific forecast. Returns null if no feedback. */
    public Double getAverageRating(int forecastId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT AVG(CAST(f.rating AS double)) FROM ForecastFeedback f WHERE f.forecastID = :fid",
                    Double.class)
                    .setParameter("fid", forecastId)
                    .getSingleResult();
        } catch (Exception e) {
            return null;
        } finally {
            em.close();
        }
    }

    /** Get all feedback for admin view (latest first). */
    public List<ForecastFeedback> getAllFeedback() {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT f FROM ForecastFeedback f ORDER BY f.createdAt DESC",
                    ForecastFeedback.class)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /** Get feedback for a specific forecast. */
    public List<ForecastFeedback> getByForecast(int forecastId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT f FROM ForecastFeedback f WHERE f.forecastID = :fid ORDER BY f.createdAt DESC",
                    ForecastFeedback.class)
                    .setParameter("fid", forecastId)
                    .getResultList();
        } catch (Exception e) {
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /** Get map of forecastId → avg rating for a list of forecastIds. */
    public java.util.Map<Integer, Double> getAvgRatingMap(List<Integer> forecastIds) {
        java.util.Map<Integer, Double> result = new java.util.HashMap<>();
        if (forecastIds == null || forecastIds.isEmpty()) return result;
        EntityManager em = getEntityManager();
        try {
            List<Object[]> rows = em.createQuery(
                    "SELECT f.forecastID, AVG(CAST(f.rating AS double)) FROM ForecastFeedback f " +
                    "WHERE f.forecastID IN :ids GROUP BY f.forecastID",
                    Object[].class)
                    .setParameter("ids", forecastIds)
                    .getResultList();
            for (Object[] row : rows) {
                result.put(((Number) row[0]).intValue(), (Double) row[1]);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            em.close();
        }
        return result;
    }
}
