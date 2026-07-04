package service;

import model.RainfallData;
import java.sql.Date;
import java.util.List;

public interface RainfallDataService {
    List<RainfallData> getRainfallByStationId(int stationId);

    List<RainfallData> getAllRainfallData();

    List<RainfallData> getFilteredRainfallData(Integer stationId, Date startDate, Date endDate);

    boolean insertRainfallData(int stationId, Date measureDate, double rainfallMM);

    boolean updateRainfallData(int logId, int stationId, Date measureDate, double rainfallMM);

    boolean deleteRainfallData(int logId);

    Double getActualRainfallForMonth(int stationId, String monthStr);
}
