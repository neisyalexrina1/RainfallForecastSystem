package dao;

import jakarta.persistence.EntityManager;
import model.RevenueTimeSeries;
import java.util.List;

public class RevenueDAO extends BaseDAO {

    public List<RevenueTimeSeries> getLastNMonths(int n) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                    "SELECT r FROM RevenueTimeSeries r ORDER BY r.revenueMonth DESC",
                    RevenueTimeSeries.class)
                    .setMaxResults(n)
                    .getResultList();
        } finally {
            em.close();
        }
    }

    public double getTotalRevenue() {
        EntityManager em = getEntityManager();
        try {
            Double result = em.createQuery(
                    "SELECT SUM(r.totalRevenue) FROM RevenueTimeSeries r", Double.class)
                    .getSingleResult();
            return result == null ? 0 : result;
        } finally {
            em.close();
        }
    }

    public double getThisMonthRevenue() {
        EntityManager em = getEntityManager();
        try {
            Object result = em.createNativeQuery(
                    "SELECT ISNULL(SUM(TotalRevenue),0) FROM RevenueTimeSeries " +
                            "WHERE YEAR(RevenueMonth)=YEAR(GETDATE()) AND MONTH(RevenueMonth)=MONTH(GETDATE())")
                    .getSingleResult();
            return result == null ? 0 : ((Number) result).doubleValue();
        } finally {
            em.close();
        }
    }

    public int getThisMonthNewSubs() {
        EntityManager em = getEntityManager();
        try {
            Object result = em.createNativeQuery(
                    "SELECT ISNULL(SUM(NewSubscribers),0) FROM RevenueTimeSeries " +
                            "WHERE YEAR(RevenueMonth)=YEAR(GETDATE()) AND MONTH(RevenueMonth)=MONTH(GETDATE())")
                    .getSingleResult();
            return result == null ? 0 : ((Number) result).intValue();
        } finally {
            em.close();
        }
    }

    public int getThisMonthChurned() {
        EntityManager em = getEntityManager();
        try {
            Object result = em.createNativeQuery(
                    "SELECT ISNULL(SUM(Churned),0) FROM RevenueTimeSeries " +
                            "WHERE YEAR(RevenueMonth)=YEAR(GETDATE()) AND MONTH(RevenueMonth)=MONTH(GETDATE())")
                    .getSingleResult();
            return result == null ? 0 : ((Number) result).intValue();
        } finally {
            em.close();
        }
    }
}
