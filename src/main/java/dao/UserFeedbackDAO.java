package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.UserFeedback;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class UserFeedbackDAO extends BaseDAO {

    /** Insert a new feedback. Returns true on success. */
    public boolean save(UserFeedback fb) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            fb.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            if (fb.getStatus() == null) fb.setStatus("New");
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

    /** Get all feedback for admin view (latest first), with username joined from Users table. */
    @SuppressWarnings("unchecked")
    public List<UserFeedback> getAllForAdmin() {
        EntityManager em = getEntityManager();
        try {
            List<Object[]> rows = em.createNativeQuery(
                "SELECT f.FeedbackID, f.UserID, u.Username, f.Category, f.Subject, f.Content, " +
                "f.Status, f.AdminNote, f.CreatedAt, f.UpdatedAt " +
                "FROM UserFeedback f " +
                "LEFT JOIN Users u ON f.UserID = u.UserID " +
                "ORDER BY f.CreatedAt DESC"
            ).getResultList();

            List<UserFeedback> result = new ArrayList<>();
            for (Object[] row : rows) {
                UserFeedback fb = new UserFeedback();
                fb.setFeedbackID(((Number) row[0]).intValue());
                fb.setUserID(((Number) row[1]).intValue());
                fb.setUsername(row[2] != null ? (String) row[2] : "N/A");
                fb.setCategory((String) row[3]);
                fb.setSubject((String) row[4]);
                fb.setContent((String) row[5]);
                fb.setStatus((String) row[6]);
                fb.setAdminNote(row[7] != null ? (String) row[7] : "");
                fb.setCreatedAt(row[8] != null ? new Timestamp(((java.util.Date) row[8]).getTime()) : null);
                fb.setUpdatedAt(row[9] != null ? new Timestamp(((java.util.Date) row[9]).getTime()) : null);
                result.add(fb);
            }
            return result;
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /** Get feedback submitted by a specific user (latest first). */
    public List<UserFeedback> getByUser(int userId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                "SELECT f FROM UserFeedback f WHERE f.userID = :uid ORDER BY f.createdAt DESC",
                UserFeedback.class)
                .setParameter("uid", userId)
                .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /** Find a single feedback by PK. */
    public UserFeedback findById(int id) {
        EntityManager em = getEntityManager();
        try {
            return em.find(UserFeedback.class, id);
        } catch (Exception e) {
            return null;
        } finally {
            em.close();
        }
    }

    /** Admin: update status and optional admin note. */
    public boolean updateStatus(int id, String status, String adminNote) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            UserFeedback fb = em.find(UserFeedback.class, id);
            if (fb == null) return false;
            fb.setStatus(status);
            fb.setAdminNote(adminNote);
            fb.setUpdatedAt(new Timestamp(System.currentTimeMillis()));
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

    /** Delete a feedback by PK. Returns true on success. */
    public boolean delete(int id) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            UserFeedback fb = em.find(UserFeedback.class, id);
            if (fb != null) em.remove(fb);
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

    /** Count unread (New) feedback for admin dashboard badge. */
    public long countNew() {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                "SELECT COUNT(f) FROM UserFeedback f WHERE f.status = 'New'", Long.class)
                .getSingleResult();
        } catch (Exception e) {
            return 0;
        } finally {
            em.close();
        }
    }
}
