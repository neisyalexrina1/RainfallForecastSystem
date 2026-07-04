<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản Lý Yêu Cầu — Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .admin-container { max-width: 1200px; margin: 0 auto; padding-top: 1rem; }
        
        .kpi-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 32px; }
        .kpi-card { background: var(--bg-white); border: 1px solid var(--border-color); border-radius: 12px; padding: 24px; text-align: center; box-shadow: var(--shadow-sm); }
        .kpi-value { font-size: 2.2rem; font-weight: 700; color: var(--text-main); line-height: 1; margin-bottom: 8px; }
        .kpi-label { font-size: 0.85rem; color: var(--text-muted); font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; }
        
        .kpi-card.pending .kpi-value { color: #f59e0b; }
        .kpi-card.processing .kpi-value { color: #0ea5e9; }
        .kpi-card.ready .kpi-value { color: #10b981; }

        .section-title { font-size: 1.15rem; font-weight: 600; margin: 32px 0 16px; color: var(--text-main); display: flex; align-items: center; gap: 8px; }
        
        .req-table { width: 100%; border-collapse: collapse; background: var(--bg-white); border-radius: 12px; overflow: hidden; box-shadow: var(--shadow-sm); border: 1px solid var(--border-color); font-size: 0.9rem; }
        .req-table th { background: rgba(0,0,0,0.02); color: var(--text-muted); font-size: 0.8rem; font-weight: 600; text-transform: uppercase; padding: 12px 16px; text-align: left; border-bottom: 1px solid var(--border-color); }
        .req-table td { padding: 14px 16px; border-bottom: 1px solid var(--border-color); vertical-align: middle; }
        .req-table tr:last-child td { border-bottom: none; }
        
        .badge { display: inline-flex; align-items: center; gap: 4px; padding: 4px 10px; border-radius: 6px; font-size: 0.75rem; font-weight: 600; border: 1px solid transparent; }
        .badge-PENDING { background: rgba(245,158,11,0.1); color: #d97706; border-color: rgba(245,158,11,0.2); }
        .badge-PROCESSING { background: rgba(14,165,233,0.1); color: #0284c7; border-color: rgba(14,165,233,0.2); }
        .badge-READY { background: rgba(16,185,129,0.1); color: #059669; border-color: rgba(16,185,129,0.2); }
        .badge-DELIVERED { background: rgba(25,135,84,0.1); color: #198754; border-color: rgba(25,135,84,0.2); }
        .badge-CANCELLED { background: rgba(220,53,69,0.1); color: #dc3545; border-color: rgba(220,53,69,0.2); }

        .btn-advance { background: var(--primary-color); border: none; color: #fff; border-radius: 6px; padding: 6px 14px; font-size: 0.8rem; cursor: pointer; transition: .2s; font-weight: 500; }
        .btn-advance:hover { background: var(--primary-dark); }
        
        .btn-cancel { background: transparent; border: 1px solid var(--danger-color); color: var(--danger-color); border-radius: 6px; padding: 5px 12px; font-size: 0.8rem; cursor: pointer; transition: .2s; font-weight: 500; }
        .btn-cancel:hover { background: var(--danger-color); color: #fff; }

        .avatar-small { width: 24px; height: 24px; border-radius: 50%; background: var(--bg-light); display: inline-flex; align-items: center; justify-content: center; font-size: 0.7rem; font-weight: 600; color: var(--text-muted); margin-right: 8px; vertical-align: middle; }
    </style>
</head>
<body class="admin-theme">
    <div class="dashboard-container">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <a href="${pageContext.request.contextPath}/admin" class="logo">
                    <i class="fa-solid fa-lock"></i> Admin Panel
                </a>
            </div>
            <ul class="sidebar-menu">
                <li><a href="${pageContext.request.contextPath}/admin?action=dashboard"><i class="fa-solid fa-chart-line"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=manageStations"><i class="fa-solid fa-map-location-dot"></i> Manage Stations</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=rainfallData"><i class="fa-solid fa-database"></i> Rainfall Data</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=forecastLogs"><i class="fa-solid fa-list"></i> Forecast Logs</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=manageUsers"><i class="fa-solid fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=manageOrders"><i class="fa-solid fa-receipt"></i> Orders</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/requests" class="active"><i class="fa-solid fa-list-check"></i> Admin Requests</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=feedback"><i class="fa-solid fa-comment-dots"></i> User Feedback</a></li>
                <li><a href="${pageContext.request.contextPath}/admin?action=profile"><i class="fa-solid fa-user"></i> Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="page-header">
                <div>
                    <h1>Quản Lý Yêu Cầu Dự Báo</h1>
                    <p class="text-muted">Theo dõi và vận hành các yêu cầu từ hàng đợi (Queue)</p>
                </div>
                <div class="user-profile">
                    <span class="badge"
                        style="background-color: var(--danger-color); color: white;">ADMIN</span>
                    <div class="avatar" style="background-color: var(--danger-color);">A</div>
                </div>
            </header>

            <div class="admin-container">
                <c:if test="${not empty sessionScope.reqMsg}">
                    <div class="alert alert-success">${sessionScope.reqMsg}</div>
                    <c:remove var="reqMsg" scope="session"/>
                </c:if>
                <c:if test="${not empty sessionScope.reqErr}">
                    <div class="alert alert-danger">${sessionScope.reqErr}</div>
                    <c:remove var="reqErr" scope="session"/>
                </c:if>

                <!-- KPI Cards -->
                <div class="kpi-row">
                    <div class="kpi-card pending">
                        <div class="kpi-value">${pendingCount}</div>
                        <div class="kpi-label"><i class="fas fa-clock" style="margin-right:4px;"></i> Chờ xử lý</div>
                    </div>
                    <div class="kpi-card processing">
                        <div class="kpi-value">
                           <c:out value="${fn:length(queue) - pendingCount}" default="0"/>
                        </div>
                        <div class="kpi-label"><i class="fas fa-spinner" style="margin-right:4px;"></i> Đang xử lý</div>
                    </div>
                    <div class="kpi-card ready">
                        <div class="kpi-value">${fn:length(allRequests)}</div>
                        <div class="kpi-label"><i class="fas fa-list" style="margin-right:4px;"></i> Tổng tất cả</div>
                    </div>
                </div>

                <!-- Queue -->
                <h2 class="section-title"><i class="fas fa-hourglass-half" style="color:#f59e0b;"></i> Hàng đợi (Pending + Processing)</h2>
                <c:choose>
                    <c:when test="${empty queue}">
                        <div style="background: var(--bg-white); border: 1px dashed var(--border-color); border-radius: 12px; padding: 40px; text-align: center; color: var(--text-muted); margin-bottom: 32px;">
                            <i class="fas fa-check-circle" style="font-size: 2.5rem; margin-bottom: 12px; color: #10b981;"></i>
                            <p>Mọi yêu cầu đã được xử lý xong!</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table class="req-table" style="margin-bottom:36px;">
                            <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>User</th>
                                        <th>Trạm đo</th>
                                        <th>Trạng thái</th>
                                    <th>Yêu cầu lúc</th>
                                    <th>Hành động</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="r" items="${queue}">
                                <tr>
                                    <td style="font-weight: 500; color: var(--text-muted);">#${r.requestID}</td>
                                    <td style="font-weight: 500;"><span class="avatar-small">${r.username.substring(0,1).toUpperCase()}</span> ${r.username}</td>
                                    <td><i class="fas fa-map-marker-alt" style="color:var(--primary-color);margin-right:6px;"></i>${r.stationName}</td>
                                    <td><span class="badge badge-${r.status}">${r.status}</span></td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">${r.requestedAt}</td>
                                    <td style="display: flex; gap: 8px;">
                                        <form method="post" action="${pageContext.request.contextPath}/admin/requests">
                                            <input type="hidden" name="action" value="advance">
                                            <input type="hidden" name="requestID" value="${r.requestID}">
                                            <button type="submit" class="btn-advance"><i class="fas fa-forward-step" style="margin-right:4px;"></i> Tiến</button>
                                        </form>
                                        <form method="post" action="${pageContext.request.contextPath}/admin/requests">
                                            <input type="hidden" name="action" value="cancel">
                                            <input type="hidden" name="requestID" value="${r.requestID}">
                                            <button type="submit" class="btn-cancel" onclick="return confirm('Xác nhận huỷ yêu cầu này?')"><i class="fas fa-times"></i></button>
                                        </form>
                                    </td>
                                </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </c:otherwise>
                </c:choose>

                <!-- All Requests History -->
                <h2 class="section-title"><i class="fas fa-history" style="color:var(--primary-color);"></i> Lịch sử quản lý yêu cầu</h2>
                <c:choose>
                    <c:when test="${empty allRequests}">
                        <div style="background: var(--bg-white); border: 1px dashed var(--border-color); border-radius: 12px; padding: 40px; text-align: center; color: var(--text-muted); margin-bottom: 32px;">
                            <i class="fas fa-inbox" style="font-size: 2.5rem; margin-bottom: 12px; opacity: 0.5;"></i>
                            <p>Chưa có dữ liệu giao dịch yêu cầu nào.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table class="req-table">
                            <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>User</th>
                                        <th>Trạm đo</th>
                                        <th>Trạng thái</th>
                                    <th>Yêu cầu lúc</th>
                                    <th>Hoàn thành lúc</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="r" items="${allRequests}">
                                <tr>
                                    <td style="font-weight: 500; color: var(--text-muted);">#${r.requestID}</td>
                                    <td style="font-weight: 500;"><span class="avatar-small">${r.username.substring(0,1).toUpperCase()}</span> ${r.username}</td>
                                    <td><i class="fas fa-map-marker-alt" style="color:var(--primary-color);margin-right:6px;"></i>${r.stationName}</td>
                                    <td><span class="badge badge-${r.status}">${r.status}</span></td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">${r.requestedAt}</td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">
                                        <c:choose>
                                            <c:when test="${not empty r.deliveredAt}">${r.deliveredAt}</c:when>
                                            <c:otherwise>---</c:otherwise>
                                        </c:choose>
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
</body>
</html>