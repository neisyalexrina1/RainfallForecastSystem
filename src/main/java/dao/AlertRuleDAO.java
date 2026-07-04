package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import model.AlertRule;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class AlertRuleDAO extends BaseDAO {

    public boolean save(AlertRule rule) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            rule.setCreatedAt(new Timestamp(System.currentTimeMillis()));
            em.persist(rule);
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

    public boolean delete(int alertId) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            AlertRule rule = em.find(AlertRule.class, alertId);
            if (rule != null) {
                em.remove(rule);
                tx.commit();
                return true;
            }
            tx.rollback();
            return false;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    public boolean toggleActive(int alertId) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            AlertRule rule = em.find(AlertRule.class, alertId);
            if (rule != null) {
                rule.setActive(!rule.isActive());
                em.merge(rule);
                tx.commit();
                return true;
            }
            tx.rollback();
            return false;
        } catch (Exception e) {
            if (tx.isActive()) tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    /** All alert rules for a specific user, latest first. */
    public List<AlertRule> getByUser(int userId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM AlertRule a WHERE a.userID = :uid ORDER BY a.createdAt DESC",
                    AlertRule.class)
                    .setParameter("uid", userId)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }

    /**
     * All active alert rules for a given station — used by AlertNotificationService
     * to check after each forecast is saved.
     */
    public List<AlertRule> getActiveByStation(int stationId) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT a FROM AlertRule a WHERE a.stationID = :sid AND a.active = true",
                    AlertRule.class)
                    .setParameter("sid", stationId)
                    .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }
}
