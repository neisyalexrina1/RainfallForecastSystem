package dao;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityTransaction;
import jakarta.persistence.TypedQuery;
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;
import model.RainfallData;

public class RainfallDataDAO extends BaseDAO {

    public List<RainfallData> getRainfallByStationId(int stationId) {
        return getFilteredRainfallData(stationId, null, null);
    }

    public List<RainfallData> getAllRainfallData() {
        return getFilteredRainfallData(null, null, null);
    }

    public List<RainfallData> getFilteredRainfallData(Integer stationId, Date startDate, Date endDate) {
        EntityManager em = getEntityManager();
        try {
            StringBuilder sb = new StringBuilder("SELECT r FROM RainfallData r WHERE 1=1");
            if (stationId != null) sb.append(" AND r.stationID = :stationId");
            if (startDate != null) sb.append(" AND r.measureDate >= :startDate");
            if (endDate != null) sb.append(" AND r.measureDate <= :endDate");
            sb.append(" ORDER BY r.measureDate DESC");

            TypedQuery<RainfallData> q = em.createQuery(sb.toString(), RainfallData.class);
            if (stationId != null) q.setParameter("stationId", stationId);
            if (startDate != null) q.setParameter("startDate", startDate);
            if (endDate != null) q.setParameter("endDate", endDate);

            return q.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        } finally {
            em.close();
        }
    }



    public boolean insertRainfallData(int stationId, Date measureDate, double rainfallMM) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            RainfallData data = new RainfallData();
            data.setStationID(stationId);
            data.setMeasureDate(measureDate);
            data.setRainfallMM(rainfallMM);
            em.persist(data);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx.isActive())
                tx.rollback();
            e.printStackTrace();
            return false;
        } finally {
            em.close();
        }
    }

    public boolean updateRainfallData(int logId, int stationId, Date measureDate, double rainfallMM) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            RainfallData data = em.find(RainfallData.class, logId);
            if (data != null) {
                data.setStationID(stationId);
                data.setMeasureDate(measureDate);
                data.setRainfallMM(rainfallMM);
                em.merge(data);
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

    public boolean deleteRainfallData(int logId) {
        EntityManager em = getEntityManager();
        EntityTransaction tx = em.getTransaction();
        try {
            tx.begin();
            RainfallData data = em.find(RainfallData.class, logId);
            if (data != null) {
                em.remove(data);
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

    public Integer getLatestYearWithData() {
        EntityManager em = getEntityManager();
        try {
            Integer latestYear = em.createQuery(
                "SELECT MAX(YEAR(r.measureDate)) FROM RainfallData r", Integer.class)
                .getSingleResult();
            return latestYear;
        } catch (Exception e) {
            return null;
        } finally {
            em.close();
        }
    }

    // --- AGGREGATION METHODS FOR DASHBOARD ---

    public List<Object[]> getYearlyAggregates(int limitYears) {
        EntityManager em = getEntityManager();
        try {
            int startYear = java.time.LocalDate.now().getYear() - limitYears + 1;
            return em.createQuery(
                "SELECT YEAR(r.measureDate) as yr, r.stationID, SUM(r.rainfallMM) " +
                "FROM RainfallData r " +
                "WHERE YEAR(r.measureDate) >= :startYear " +
                "GROUP BY YEAR(r.measureDate), r.stationID " +
                "ORDER BY yr ASC", Object[].class)
                .setParameter("startYear", startYear)
                .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new java.util.ArrayList<>();
        } finally {
            em.close();
        }
    }

    public List<Object[]> getMonthlyAggregates(int year) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                "SELECT MONTH(r.measureDate) as mo, r.stationID, SUM(r.rainfallMM) " +
                "FROM RainfallData r " +
                "WHERE YEAR(r.measureDate) = :year " +
                "GROUP BY MONTH(r.measureDate), r.stationID " +
                "ORDER BY mo ASC", Object[].class)
                .setParameter("year", year)
                .getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return new java.util.ArrayList<>();
        } finally {
            em.close();
        }
    }

    public List<Object[]> getDailyData(Date startDate, Date endDate) {
        EntityManager em = getEntityManager();
        try {
            return em.createQuery(
                "SELECT r.measureDate as dt, r.stationID, r.rainfallMM " +
                "FROM RainfallData r " +
                "WHERE r.measureDate BETWEEN :start AND :end " +
                "ORDER BY dt DESC", Object[].class)
                .setParameter("start", startDate)
                .setParameter("end", endDate)
                .getResultList();
        } finally {
            em.close();
        }
    }

    public Double getActualRainfallForMonth(int stationId, String monthStr) {
        EntityManager em = getEntityManager();
        try {
            int year = Integer.parseInt(monthStr.substring(0, 4));
            int month = Integer.parseInt(monthStr.substring(5, 7));
            Double sum = em.createQuery(
                "SELECT SUM(r.rainfallMM) FROM RainfallData r " +
                "WHERE r.stationID = :stationId " +
                "AND YEAR(r.measureDate) = :year " +
                "AND MONTH(r.measureDate) = :month", Double.class)
                .setParameter("stationId", stationId)
                .setParameter("year", year)
                .setParameter("month", month)
                .getSingleResult();
            return sum != null ? sum : 0.0;
        } catch (Exception e) {
            return 0.0;
        } finally {
            em.close();
        }
    }
}
