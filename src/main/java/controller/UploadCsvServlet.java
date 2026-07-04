package controller;

import dao.RainfallDataDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.IOException;
import java.sql.Date;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Handles CSV upload for rainfall data.
 * 
 * Expects a staged multipart form with:
 * - 1..N parts named "csvFiles" (the actual CSV files)
 * - For each file at index i, a parameter "stationId_i" (e.g. stationId_0=1,
 * stationId_1=2)
 * 
 * Null / empty / literal-"null" prcp values are SKIPPED (not treated as 0mm).
 */
@WebServlet("/UploadCsvServlet")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, // 2MB buffer
        maxFileSize = 1024 * 1024 * 50, // 50MB per file
        maxRequestSize = 1024 * 1024 * 300 // 300MB total
)
public class UploadCsvServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ── Auth guard ──────────────────────────────────────────────────────────
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        User user = (User) session.getAttribute("user");
        if (!"Admin".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect("error403.jsp");
            return;
        }

        RainfallDataDAO dao = new RainfallDataDAO();

        // ── Collect all CSV file parts in order ────────────────────────────────
        List<Part> csvParts = new ArrayList<>();
        for (Part p : request.getParts()) {
            if ("csvFiles".equals(p.getName()) && p.getSize() > 0) {
                String fn = p.getSubmittedFileName();
                if (fn != null && fn.toLowerCase().endsWith(".csv")) {
                    csvParts.add(p);
                }
            }
        }

        if (csvParts.isEmpty()) {
            request.setAttribute("errorMessage", "Không tìm thấy file CSV hợp lệ nào để nạp.");
            request.getRequestDispatcher("AdminServlet?action=dashboard").forward(request, response);
            return;
        }

        // ── Process each file ──────────────────────────────────────────────────
        Map<String, Integer> resultMap = new LinkedHashMap<>(); // stationLabel → rows inserted
        Map<String, String> errorMap = new LinkedHashMap<>(); // filename → error message
        int totalInserted = 0;

        for (int i = 0; i < csvParts.size(); i++) {
            Part filePart = csvParts.get(i);
            String filename = filePart.getSubmittedFileName();

            // Read station ID for this file from stationId_0, stationId_1, ...
            String stationIdParam = request.getParameter("stationId_" + i);
            int stationId;
            try {
                stationId = Integer.parseInt(stationIdParam);
                if (stationId <= 0)
                    throw new NumberFormatException("invalid");
            } catch (NumberFormatException e) {
                errorMap.put(filename, "Chưa chọn trạm cho file này — đã bỏ qua.");
                continue;
            }

            // Get the station label (reuse stationId as fallback label)
            String stationLabel = "Trạm #" + stationId;
            String stationLabelParam = request.getParameter("stationName_" + i);
            if (stationLabelParam != null && !stationLabelParam.isEmpty()) {
                stationLabel = stationLabelParam;
            }

            // Parse the CSV
            int successCount = 0;
            int skippedNull = 0;

            try (InputStream is = filePart.getInputStream();
                    BufferedReader rdr = new BufferedReader(new InputStreamReader(is, "UTF-8"))) {

                String line;
                boolean isHeader = true;
                int dateIndex = -1;
                int prcpIndex = -1;

                while ((line = rdr.readLine()) != null) {
                    if (line.trim().isEmpty())
                        continue;

                    // Strip UTF-8 BOM if present on first char of first line
                    if (isHeader && line.startsWith("\uFEFF")) {
                        line = line.substring(1);
                    }

                    String[] cols = line.split(",");

                    if (isHeader) {
                        // Detect columns by header name
                        for (int c = 0; c < cols.length; c++) {
                            String h = cols[c].trim().toLowerCase();
                            if (h.equals("date"))
                                dateIndex = c;
                            if (h.equals("prcp") || h.equals("rainfall_mm") || h.equals("actual_rainfall"))
                                prcpIndex = c;
                        }
                        isHeader = false;
                        if (dateIndex < 0 || prcpIndex < 0) {
                            errorMap.put(filename,
                                    "Không tìm thấy cột 'date' hoặc 'prcp'/'rainfall_mm'. Header: " + line);
                            break;
                        }
                        continue;
                    }

                    if (cols.length > Math.max(dateIndex, prcpIndex)) {
                        String dateStr = cols[dateIndex].trim();
                        String prcpStr = cols[prcpIndex].trim();

                        // ── NULL / missing rainfall → SKIP (not treated as 0mm) ──
                        if (prcpStr.isEmpty()
                                || prcpStr.equalsIgnoreCase("null")
                                || prcpStr.equals("--")
                                || prcpStr.equals("NA")
                                || prcpStr.equals("NaN")) {
                            skippedNull++;
                            continue;
                        }

                        try {
                            // Strip timestamp suffix (e.g. "2020-01-01 00:00:00" → "2020-01-01")
                            if (dateStr.contains(" "))
                                dateStr = dateStr.split(" ")[0].trim();

                            Date measureDate = Date.valueOf(dateStr);
                            double rainfallMM = Double.parseDouble(prcpStr);
                            boolean inserted = dao.insertRainfallData(stationId, measureDate, rainfallMM);
                            if (inserted)
                                successCount++;

                        } catch (Exception ex) {
                            System.out.println("[UploadCsv] Bỏ qua dòng parse lỗi: " + line);
                        }
                    }
                }

            } catch (Exception e) {
                errorMap.put(filename, "Lỗi đọc file: " + e.getMessage());
                continue;
            }

            totalInserted += successCount;
            String detail = successCount + " dòng đã nạp";
            if (skippedNull > 0)
                detail += ", " + skippedNull + " dòng null bỏ qua";
            resultMap.put(stationLabel + " (" + filename + ")", successCount);
            System.out.println("[UploadCsv] " + stationLabel + " / " + filename
                    + ": " + detail);
        }

        // ── Build summary message ──────────────────────────────────────────────
        StringBuilder msg = new StringBuilder();
        if (!resultMap.isEmpty()) {
            msg.append("✅ Nạp thành công tổng <strong>").append(totalInserted)
                    .append("</strong> bản ghi. Chi tiết:<br>");
            for (Map.Entry<String, Integer> e : resultMap.entrySet()) {
                msg.append("&nbsp;• <strong>").append(e.getKey()).append("</strong>: ")
                        .append(e.getValue()).append(" dòng<br>");
            }
        }
        if (!errorMap.isEmpty()) {
            if (msg.length() > 0)
                msg.append("<br>");
            msg.append("⚠️ Lỗi một số file:<br>");
            for (Map.Entry<String, String> e : errorMap.entrySet()) {
                msg.append("&nbsp;• <em>").append(e.getKey()).append("</em>: ")
                        .append(e.getValue()).append("<br>");
            }
        }
        if (msg.length() == 0) {
            msg.append("Không có dữ liệu nào được nạp. Kiểm tra lại file và trạm đã chọn.");
        }

        request.setAttribute("successMessage", msg.toString());
        request.getRequestDispatcher("AdminServlet?action=dashboard").forward(request, response);
    }
}
