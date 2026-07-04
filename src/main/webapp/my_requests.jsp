<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Yêu Cầu Của Tôi — Rainfall Analytics</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .cart-container { max-width: 1000px; margin: 0 auto; padding-top: 1rem; }
        .tab-nav { display: flex; gap: 1rem; border-bottom: 1px solid var(--border-color); margin-bottom: 2rem; }
        .tab-link { padding: 0.75rem 1.5rem; color: var(--text-muted); font-weight: 500; border-bottom: 2px solid transparent; transition: all 0.2s; font-size: 0.95rem; }
        .tab-link:hover { color: var(--primary-color); text-decoration: none; }
        .tab-link.active { color: var(--primary-color); border-bottom-color: var(--primary-color); font-weight: 600; }
        
        .req-table { width: 100%; border-collapse: collapse; background: var(--bg-white); border-radius: 12px; overflow: hidden; box-shadow: var(--shadow-sm); border: 1px solid var(--border-color); }
        .req-table th { background: rgba(0,0,0,0.02); color: var(--text-muted); font-size: 0.8rem; font-weight: 600; text-transform: uppercase; padding: 14px 16px; text-align: left; border-bottom: 1px solid var(--border-color); }
        .req-table td { padding: 14px 16px; border-bottom: 1px solid var(--border-color); font-size: 0.9rem; vertical-align: middle; }
        .req-table tr:last-child td { border-bottom: none; }
        
        .badge { display: inline-flex; align-items: center; gap: 5px; padding: 4px 10px; border-radius: 6px; font-size: 0.78rem; font-weight: 600; border: 1px solid transparent; }
        .badge-PENDING { background: var(--bg-light); color: var(--text-muted); border-color: var(--border-color); }
        .badge-PROCESSING { background: rgba(255,193,7,0.15); color: #d39e00; border-color: rgba(255,193,7,0.3); }
        .badge-READY { background: rgba(13,110,253,0.1); color: #0d6efd; border-color: rgba(13,110,253,0.2); }
        .badge-DELIVERED { background: rgba(25,135,84,0.1); color: #198754; border-color: rgba(25,135,84,0.2); }
        .badge-CANCELLED { background: rgba(220,53,69,0.1); color: #dc3545; border-color: rgba(220,53,69,0.2); }

        .result-btn { background: var(--bg-light); border: 1px solid var(--border-color); color: var(--primary-color); border-radius: 6px; padding: 5px 12px; font-size: 0.8rem; cursor: pointer; transition: .2s; font-weight: 500; }
        .result-btn:hover { background: var(--primary-color); color: #fff; border-color: var(--primary-color); }
        
        .cancel-btn { background: transparent; border: 1px solid var(--danger-color); color: var(--danger-color); border-radius: 6px; padding: 5px 12px; font-size: 0.8rem; cursor: pointer; transition: .2s; font-weight: 500; }
        .cancel-btn:hover { background: var(--danger-color); color: #fff; }

        .empty-state { text-align: center; padding: 60px 20px; color: var(--text-muted); background: var(--bg-white); border-radius: 12px; border: 1px dashed var(--border-color); }
        .empty-state i { font-size: 3rem; margin-bottom: 16px; display: block; opacity: 0.5; }

        /* Modal */
        .modal-overlay { display: none; position: fixed; inset: 0; background: rgba(0, 0, 0, .5); z-index: 1000; justify-content: center; align-items: center; backdrop-filter: blur(4px); }
        .modal-overlay.active { display: flex; }
        .modal { background: var(--bg-white); border-radius: 12px; padding: 28px; max-width: 650px; width: 90%; max-height: 85vh; overflow-y: auto; box-shadow: 0 10px 40px rgba(0,0,0,0.15); border: 1px solid var(--border-color); }
        .modal h3 { color: var(--text-main); margin-bottom: 16px; display: flex; align-items: center; justify-content: space-between; font-size: 1.25rem; }
        .modal .result-container { background: var(--bg-white); font-size: 0.95rem; color: var(--text-main); }
        .modal-close { background: var(--bg-light); border: 1px solid var(--border-color); color: var(--text-main); border-radius: 6px; padding: 6px 16px; cursor: pointer; transition: .2s; font-weight: 500; }
        .modal-close:hover { background: #e2e8f0; }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <a href="${pageContext.request.contextPath}/" class="logo">
                    <i class="fa-solid fa-cloud-rain"></i> Rainfall Analytics
                </a>
            </div>
            <ul class="sidebar-menu">
                <li><a href="DashboardServlet"><i class="fa-solid fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="DashboardServlet?stations=true"><i class="fa-solid fa-broadcast-tower"></i> Stations</a></li>
                <li><a href="DashboardServlet?history=true"><i class="fa-solid fa-clock-rotate-left"></i> Historical Data</a></li>
                <li><a href="compare"><i class="fa-solid fa-code-compare"></i> Compare Stations</a></li>
                <li><a href="alerts"><i class="fa-solid fa-bell"></i> Alert Rules</a></li>
                <li><a href="cart" class="active"><i class="fa-solid fa-cart-shopping"></i> Report Cart</a></li>
                <c:choose>
                    <c:when test="${sessionScope.user.tier == 'Pro' || sessionScope.user.role == 'Admin'}">
                        <li><a href="ForecastServlet"><i class="fa-solid fa-wand-magic-sparkles"></i> AI Forecast</a></li>
                        <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot</a></li>
                    </c:when>
                    <c:otherwise>
                        <li><a href="#" onclick="openUpgradeModal(); return false;" style="opacity:0.55;" title="Pro feature"><i class="fa-solid fa-lock" style="font-size:0.8em;"></i> AI Forecast</a></li>
                        <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot <span style="font-size:0.68rem;background:rgba(245,158,11,0.15);color:#b45309;padding:1px 6px;border-radius:8px;margin-left:2px;">Free</span></a></li>
                    </c:otherwise>
                </c:choose>
                <c:if test="${sessionScope.user.tier == 'Free'}">
                    <li><a href="#" onclick="openUpgradeModal(); return false;" class="text-warning"><i class="fa-solid fa-crown"></i> Upgrade to Pro</a></li>
                </c:if>
                <li><a href="profile.jsp"><i class="fa-solid fa-user"></i> Profile</a></li>
                <li><a href="AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="page-header">
                <div>
                    <h1>Report Center</h1>
                    <p class="text-muted">Quản lý giỏ báo cáo và lịch sử yêu cầu của bạn</p>
                </div>
                <div class="user-profile">
                    <span class="badge ${sessionScope.user.tier == 'Pro' ? 'badge-pro' : 'badge-free'}">
                        ${sessionScope.user.tier} Plan
                    </span>
                </div>
            </header>

            <div class="cart-container">
                <!-- Navigation Tabs -->
                <div class="tab-nav">
                    <a href="cart" class="tab-link"><i class="fas fa-shopping-cart"></i> Giỏ báo cáo</a>
                    <a href="requests" class="tab-link active"><i class="fas fa-list-check"></i> Yêu cầu của tôi</a>
                </div>

                <c:if test="${not empty sessionScope.reqMsg}">
                    <div class="alert alert-success">${sessionScope.reqMsg}</div>
                    <c:remove var="reqMsg" scope="session"/>
                </c:if>
                <c:if test="${not empty sessionScope.reqErr}">
                    <div class="alert alert-danger">${sessionScope.reqErr}</div>
                    <c:remove var="reqErr" scope="session"/>
                </c:if>

                <h3 style="margin-bottom: 1rem;">Lịch sử yêu cầu dự báo</h3>

                <c:choose>
                    <c:when test="${empty myRequests}">
                        <div class="empty-state">
                            <i class="fas fa-inbox"></i>
                            <h4 style="margin-bottom:0.5rem; color:var(--text-main);">Bạn chưa có yêu cầu nào</h4>
                            <p><a href="${pageContext.request.contextPath}/cart" style="font-weight: 500;">Tạo báo cáo ngay</a></p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table class="req-table">
                            <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>Trạm đo</th>
                                        <th>Trạng thái</th>
                                    <th>Gửi lúc</th>
                                    <th>Trả kết quả lúc</th>
                                    <th>Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${myRequests}">
                                <tr>
                                    <td>#${item.requestID}</td>
                                    <td style="font-weight: 500;"><i class="fas fa-map-marker-alt" style="color:var(--primary-color);margin-right:6px;"></i>${item.stationName}</td>
                                    <td>
                                        <span class="badge badge-${item.status}">
                                            <c:choose>
                                                <c:when test="${item.status == 'PENDING'}"><i class="fas fa-clock"></i> Chờ xử lý</c:when>
                                                <c:when test="${item.status == 'PROCESSING'}"><i class="fas fa-spinner fa-spin"></i> Đang tính</c:when>
                                                <c:when test="${item.status == 'READY'}"><i class="fas fa-check-circle"></i> Có kết quả</c:when>
                                                <c:when test="${item.status == 'DELIVERED'}"><i class="fas fa-envelope"></i> Đã gửi email</c:when>
                                                <c:when test="${item.status == 'CANCELLED'}"><i class="fas fa-times-circle"></i> Bị huỷ</c:when>
                                                <c:otherwise>${item.status}</c:otherwise>
                                            </c:choose>
                                        </span>
                                    </td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">${item.requestedAt}</td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">
                                        <c:choose>
                                            <c:when test="${not empty item.deliveredAt}">${item.deliveredAt}</c:when>
                                            <c:otherwise>---</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:if test="${item.status == 'READY' || item.status == 'DELIVERED'}">
                                            <button type="button" class="result-btn" onclick="openResultModal(${item.requestID})"><i class="fas fa-eye"></i> Xem KQ</button>
                                        </c:if>
                                        <c:if test="${item.status == 'PENDING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/requests" style="display:inline">
                                                <input type="hidden" name="action" value="cancel">
                                                <input type="hidden" name="requestID" value="${item.requestID}">
                                                <button type="submit" class="cancel-btn" onclick="return confirm('Huỷ yêu cầu này?')"><i class="fas fa-times"></i> Huỷ</button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>

    <div class="modal-overlay" id="resultModal">
        <div class="modal">
            <h3><span><i class="fas fa-file-alt" style="margin-right:8px;color:var(--primary-color);"></i>Kết quả dự báo</span> <button type="button" class="modal-close" onclick="closeResultModal()"><i class="fas fa-times"></i></button></h3>
            <div id="resultContent" class="result-container">Đang tải...</div>
        </div>
    </div>

    <script>
        function openResultModal(reqId) {
            document.getElementById('resultModal').classList.add('active');
            document.getElementById('resultContent').innerHTML = "<div style='text-align:center; padding: 20px;'><i class='fas fa-spinner fa-spin'></i> Đang tải kết quả từ server...</div>";
            
             fetch('${pageContext.request.contextPath}/requests?action=viewResult&id=' + reqId)
                .then(response => {
                    if(!response.ok) throw new Error("Không thể tải kết quả.");
                    return response.text();
                })
                .then(text => {
                    try {
                        let data = JSON.parse(text);
                        if (data.status === 'error') {
                            document.getElementById('resultContent').innerHTML = "<div class='alert alert-danger'>" + data.message + "</div>";
                            return;
                        }
                        
                        let html = "<div style='margin-bottom: 15px;'><strong>Mô hình:</strong> " + (data.model || "N/A") + "<br/><strong>Nguồn dữ liệu:</strong> " + (data.data_source || "") + "</div>";
                        html += "<table class='req-table'><thead><tr><th>Tháng/Ngày</th><th>Dự báo (mm)</th><th>Nguy cơ</th><th>Biên độ thấp-cao</th></tr></thead><tbody>";
                        
                        if (data.forecasts && data.forecasts.length > 0) {
                            data.forecasts.forEach(f => {
                                let badgeClass = "PENDING";
                                if (f.risk_level.includes("ngập")) badgeClass = "CANCELLED"; // Red
                                else if (f.risk_level.includes("Mưa lớn")) badgeClass = "PROCESSING"; // Yellow
                                else if (f.risk_level.includes("Bình thường")) badgeClass = "DELIVERED"; // Green
                                
                                html += "<tr>";
                                html += "<td><strong>" + f.month + "</strong></td>";
                                html += "<td style='color:var(--primary-color); font-weight:bold;'>" + f.predicted_rain_mm + " mm</td>";
                                html += "<td><span class='badge badge-" + badgeClass + "'>" + f.risk_level + "</span></td>";
                                html += "<td style='font-size: 0.85em; color: var(--text-muted);'>" + (f.lower_bound || "N/A") + " - " + (f.upper_bound || "N/A") + "</td>";
                                html += "</tr>";
                            });
                        } else {
                            html += "<tr><td colspan='4' style='text-align:center'>Không có dữ liệu chi tiết</td></tr>";
                        }
                        html += "</tbody></table>";
                        document.getElementById('resultContent').innerHTML = html;
                    } catch (e) {
                         // Fallback to raw text if not JSON
                         document.getElementById('resultContent').innerHTML = "<pre style='background: var(--bg-light); padding: 16px; border-radius: 8px; white-space: pre-wrap;'>" + text + "</pre>";
                    }
                })
                .catch(err => {
                    document.getElementById('resultContent').innerHTML = "<div class='alert alert-danger'>Lỗi: " + err.message + "</div>";
                });
        }

        function closeResultModal() {
            document.getElementById('resultModal').classList.remove('active');
        }
    </script>
</body>
</html>