package service;

import dao.RainfallDataDAO;
import model.RainfallData;
import java.sql.Date;
import java.util.List;

public class RainfallDataServiceImpl implements RainfallDataService {

    private final RainfallDataDAO rainfallDataDAO;

    public RainfallDataServiceImpl() {
        this.rainfallDataDAO = new RainfallDataDAO();
    }

    @Override
    public List<RainfallData> getRainfallByStationId(int stationId) {
        return rainfallDataDAO.getRainfallByStationId(stationId);
    }

    @Override
    public List<RainfallData> getAllRainfallData() {
        return rainfallDataDAO.getAllRainfallData();
    }

    @Override
    public List<RainfallData> getFilteredRainfallData(Integer stationId, Date startDate, Date endDate) {
        return rainfallDataDAO.getFilteredRainfallData(stationId, startDate, endDate);
    }

    @Override
    public boolean insertRainfallData(int stationId, Date measureDate, double rainfallMM) {
        if (measureDate == null) {
            throw new IllegalArgumentException("Measure date cannot be null");
        }
        if (rainfallMM < 0) {
            throw new IllegalArgumentException("Rainfall value cannot be negative");
        }
        return rainfallDataDAO.insertRainfallData(stationId, measureDate, rainfallMM);
    }

    @Override
    public boolean updateRainfallData(int logId, int stationId, Date measureDate, double rainfallMM) {
        if (measureDate == null) {
            throw new IllegalArgumentException("Measure date cannot be null");
        }
        if (rainfallMM < 0) {
            throw new IllegalArgumentException("Rainfall value cannot be negative");
        }
        return rainfallDataDAO.updateRainfallData(logId, stationId, measureDate, rainfallMM);
    }

    @Override
    public boolean deleteRainfallData(int logId) {
        return rainfallDataDAO.deleteRainfallData(logId);
    }

    @Override
    public Double getActualRainfallForMonth(int stationId, String monthStr) {
        return rainfallDataDAO.getActualRainfallForMonth(stationId, monthStr);
    }
}
