<%@page contentType="text/html" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Admin Panel - Rainfall Analytics</title>
            <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
            <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap"
                rel="stylesheet">
            <link rel="stylesheet" href="css/style.css">
            <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
            <style>
                .admin-table {
                    width: 100%;
                    text-align: left;
                }

                .admin-table th,
                .admin-table td {
                    text-align: left !important;
                    vertical-align: middle !important;
                    padding: 1rem 0.75rem;
                }
            </style>
        </head>

        <body class="admin-theme">

            <div class="dashboard-container">
                <!-- Admin Sidebar -->
                <aside class="sidebar">
                    <div class="sidebar-header">
                        <a href="index.jsp" class="logo">
                            <i class="fa-solid fa-lock"></i> Admin Panel
                        </a>
                    </div>
                    <ul class="sidebar-menu">
                        <li><a href="AdminServlet?action=dashboard"
                                class="${adminPage == 'dashboard' || empty adminPage ? 'active' : ''}">
                                <i class="fa-solid fa-chart-line"></i> Dashboard</a></li>
                        <li><a href="AdminServlet?action=manageStations"
                                class="${adminPage == 'manageStations' ? 'active' : ''}">
                                <i class="fa-solid fa-map-location-dot"></i> Manage Stations</a></li>
                        <li><a href="AdminServlet?action=rainfallData"
                                class="${adminPage == 'rainfallData' ? 'active' : ''}">
                                <i class="fa-solid fa-database"></i> Rainfall Data</a></li>
                        <li><a href="AdminServlet?action=forecastLogs"
                                class="${adminPage == 'forecastLogs' ? 'active' : ''}">
                                <i class="fa-solid fa-list"></i> Forecast Logs</a></li>
                        <li><a href="AdminServlet?action=manageUsers"
                                class="${adminPage == 'manageUsers' ? 'active' : ''}">
                                <i class="fa-solid fa-users"></i> User Management</a></li>
                        <li><a href="AdminServlet?action=manageOrders"
                                class="${adminPage == 'manageOrders' ? 'active' : ''}">
                                <i class="fa-solid fa-receipt"></i> Orders</a></li>
                        <li><a href="${pageContext.request.contextPath}/admin/requests"
                                class="${pageContext.request.servletPath == '/admin_requests.jsp' ? 'active' : ''}">
                                <i class="fa-solid fa-list-check"></i> Admin Requests</a></li>
                        <li><a href="AdminServlet?action=feedback"
                                class="${adminPage == 'feedback' ? 'active' : ''}">
                                <i class="fa-solid fa-comment-dots"></i> User Feedback</a></li>
                        <li><a href="AdminServlet?action=manageVouchers"
                                class="${adminPage == 'manageVouchers' ? 'active' : ''}">
                                <i class="fa-solid fa-ticket"></i> Manage Vouchers</a></li>
                        <li><a href="AdminServlet?action=profile"
                                class="${adminPage == 'profile' ? 'active' : ''}">
                                <i class="fa-solid fa-user"></i> Profile</a></li>
                        <li><a href="AuthServlet?action=logout">
                                <i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
                    </ul>
                </aside>

                <!-- Main Content -->
                <main class="main-content">
                    <header class="page-header">
                        <div>
                            <c:choose>
                                <c:when test="${adminPage == 'manageUsers'}">
                                    <h1>User Management</h1>
                                    <p class="text-muted">Quản lý tài khoản người dùng</p>
                                </c:when>
                                <c:when test="${adminPage == 'manageOrders'}">
                                    <h1>Order Management</h1>
                                    <p class="text-muted">Quản lý đơn hàng thanh toán</p>
                                </c:when>
                                <c:when test="${adminPage == 'manageStations'}">
                                    <h1>Station Management</h1>
                                    <p class="text-muted">Quản lý trạm quan trắc</p>
                                </c:when>
                                <c:when test="${adminPage == 'rainfallData'}">
                                    <h1>Rainfall Data</h1>
                                    <p class="text-muted">Dữ liệu lượng mưa thực tế</p>
                                </c:when>
                                <c:when test="${adminPage == 'forecastLogs'}">
                                    <h1>Forecast Logs</h1>
                                    <p class="text-muted">Nhật ký dự báo AI</p>
                                </c:when>
                                <c:when test="${adminPage == 'feedback'}">
                                    <h1><i class="fa-solid fa-comment-dots" style="color:var(--primary-color);"></i> User Feedback</h1>
                                    <p class="text-muted">Quản lý phản hồi từ người dùng</p>
                                </c:when>
                                <c:when test="${adminPage == 'manageVouchers'}">
                                    <h1><i class="fa-solid fa-ticket" style="color:var(--primary-color);"></i> Quản Lý Mã Giảm Giá</h1>
                                    <p class="text-muted">Tạo, sửa, xoá mã giảm giá (voucher)</p>
                                </c:when>
                                <c:otherwise>
                                    <h1>Admin Dashboard</h1>
                                    <p class="text-muted">System Management & Analytics</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div class="user-profile">
                            <span class="badge"
                                style="background-color: var(--danger-color); color: white;">ADMIN</span>
                            <div class="avatar" style="background-color: var(--danger-color);">A</div>
                        </div>
                    </header>

                    <!-- Success/Error Message -->
                    <c:if test="${not empty successMessage}">
                        <div class="card mb-4" style="border-left: 4px solid var(--success-color);">
                            <p class="text-success" style="margin: 0;">${successMessage}</p>
                        </div>
                    </c:if>
                    <c:if test="${not empty errorMessage}">
                        <div class="card mb-4" style="border-left: 4px solid var(--danger-color);">
                            <p class="text-danger" style="margin: 0;">${errorMessage}</p>
                        </div>
                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 DASHBOARD
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'dashboard' || empty adminPage}">

                        <div class="grid-4 mb-4">
                            <div class="card" style="border-left: 4px solid var(--success-color);">
                                <h3 class="card-title text-muted" style="display:flex; justify-content:space-between;">
                                    <span>Doanh Thu Tháng Này</span>
                                    <i class="fa-solid fa-sack-dollar text-success"></i>
                                </h3>
                                <div class="card-value text-success" style="font-size: 1.8rem;">
                                    <c:set var="revFmt" value="0" />
                                    <c:if test="${not empty monthlyRevenue}">
                                        <c:set var="revFmt" value="${monthlyRevenue}" />
                                    </c:if>
                                    ${String.format("%,.0f", revFmt)} ₫
                                </div>
                            </div>
                            <div class="card" style="border-left: 4px solid var(--primary-color);">
                                <h3 class="card-title text-muted" style="display:flex; justify-content:space-between;">
                                    <span>Đăng Ký Mới</span>
                                    <i class="fa-solid fa-user-plus text-primary"></i>
                                </h3>
                                <div class="card-value">${not empty newSubs ? newSubs : 0} <span
                                        style="font-size: 1rem; color:var(--text-muted); font-weight:normal;">users</span>
                                </div>
                            </div>
                            <div class="card" style="border-left: 4px solid var(--danger-color);">
                                <h3 class="card-title text-muted" style="display:flex; justify-content:space-between;">
                                    <span>Hủy Gói (Churn)</span>
                                    <i class="fa-solid fa-user-minus text-danger"></i>
                                </h3>
                                <div class="card-value">${not empty churned ? churned : 0} <span
                                        style="font-size: 1rem; color:var(--text-muted); font-weight:normal;">users</span>
                                </div>
                            </div>
                            <div class="card" style="border-left: 4px solid #6366f1;">
                                <h3 class="card-title text-muted" style="display:flex; justify-content:space-between;">
                                    <span>Tổng Thành Viên Pro</span>
                                    <i class="fa-solid fa-crown" style="color:#6366f1;"></i>
                                </h3>
                                <div class="card-value">${proUsers} / ${totalUsers}</div>
                            </div>
                        </div>

                        <!-- Revenue & Subscriber Charts (Feature 2) -->
                        <div class="grid-2 mb-4">
                            <!-- Revenue Line Chart -->
                            <div class="card">
                                <h3 class="card-title mb-4"><i class="fa-solid fa-chart-line" style="color:var(--success-color);"></i> Doanh Thu 12 Tháng (VND)</h3>
                                <div style="position:relative; height:220px; width:100%;">
                                    <canvas id="adminRevChart"></canvas>
                                </div>
                            </div>
                            <!-- Subscriber Bar Chart -->
                            <div class="card">
                                <h3 class="card-title mb-4"><i class="fa-solid fa-users" style="color:var(--primary-color);"></i> Đăng Ký / Hủy (12 Tháng)</h3>
                                <div style="position:relative; height:220px; width:100%;">
                                    <canvas id="adminSubsChart"></canvas>
                                </div>
                            </div>
                        </div>
                        <script>
                        (function() {
                            var labels  = ${revLabels};
                            var revData = ${revData};
                            var subs    = ${subsData};
                            var churn   = ${churnData};

                            // Revenue Chart
                            var revCtx = document.getElementById('adminRevChart').getContext('2d');
                            var revGrad = revCtx.createLinearGradient(0, 0, 0, 220);
                            revGrad.addColorStop(0, 'rgba(16,185,129,0.35)');
                            revGrad.addColorStop(1, 'rgba(16,185,129,0.02)');
                            new Chart(revCtx, {
                                type: 'line',
                                data: {
                                    labels: labels,
                                    datasets: [{
                                        label: 'Doanh thu (VND)',
                                        data: revData,
                                        borderColor: '#10b981',
                                        backgroundColor: revGrad,
                                        fill: true,
                                        tension: 0.4,
                                        borderWidth: 2.5,
                                        pointRadius: 4
                                    }]
                                },
                                options: {
                                    responsive: true,
                                    maintainAspectRatio: false,
                                    plugins: { legend: { display: false },
                                        tooltip: { callbacks: { label: function(c) { return ' ' + Number(c.raw).toLocaleString('vi-VN') + ' ₫'; } } }
                                    },
                                    scales: {
                                        y: { grid: { color:'rgba(0,0,0,0.04)' }, ticks: { callback: function(v) { return (v/1000000).toFixed(0)+'M'; } } },
                                        x: { grid: { display: false } }
                                    }
                                }
                            });

                            // Subscriber Chart
                            var subCtx = document.getElementById('adminSubsChart').getContext('2d');
                            new Chart(subCtx, {
                                type: 'bar',
                                data: {
                                    labels: labels,
                                    datasets: [
                                        { label: 'Đăng ký mới', data: subs,  backgroundColor: 'rgba(99,102,241,0.75)', borderRadius: 4 },
                                        { label: 'Hủy gói',    data: churn, backgroundColor: 'rgba(239,68,68,0.65)',  borderRadius: 4 }
                                    ]
                                },
                                options: {
                                    responsive: true,
                                    maintainAspectRatio: false,
                                    plugins: { legend: { labels: { usePointStyle: true, font: { size: 11 } } } },
                                    scales: {
                                        y: { grid: { color:'rgba(0,0,0,0.04)' } },
                                        x: { grid: { display: false } }
                                    }
                                }
                            });
                        })();
                        </script>

                        <!-- System Controls -->
                        <div class="grid-2 mb-4">
                            <!-- Train AI Card -->
                            <div class="card text-center" style="border-top: 4px solid var(--primary-color);">
                                <h3><i class="fa-solid fa-brain"></i> AI Engine Control</h3>
                                <p class="text-muted mt-2 mb-4">Retrain the Prophet model with the latest historical
                                    data.</p>
                                <form action="AdminServlet" method="POST">
                                    <input type="hidden" name="action" value="trainAI">
                                    <button class="btn btn-primary"><i class="fa-solid fa-play"></i> Train Forecast
                                        Model</button>
                                </form>
                            </div>

                            <!-- Import Data Card (Staged Upload) -->
                            <div class="card" style="border-top:4px solid var(--success-color);">
                                <h3><i class="fa-solid fa-file-csv"></i> Data Import</h3>
                                <p class="text-muted mt-2 mb-3" style="font-size:0.87rem;">
                                    Chọn nhiều file CSV, gán trạm cho từng file, rồi nhấn <strong>Xác nhận nạp</strong>.
                                </p>

                                <!-- Step 1: File Picker -->
                                <label id="uploadDropZone" style="display:flex; align-items:center; justify-content:center; gap:0.5rem;
                                           border:2px dashed var(--border-color); border-radius:10px;
                                           padding:1.2rem; cursor:pointer; font-size:0.87rem;
                                           color:var(--text-muted); background:var(--bg-white);
                                           transition:border-color .2s, background .2s;"
                                    onmouseover="this.style.borderColor='var(--primary-color)'"
                                    onmouseout="this.style.borderColor='var(--border-color)'">
                                    <i class="fa-solid fa-cloud-arrow-up"
                                        style="font-size:1.2rem; color:var(--primary-color);"></i>
                                    Chọn file CSV &nbsp;<span style="font-size:0.78rem;">(giữ Ctrl để chọn nhiều)</span>
                                    <input type="file" id="csvPickerInput" accept=".csv" multiple style="display:none;"
                                        onchange="csvHandlePick(this.files)">
                                </label>

                                <!-- Step 2: Preview Table -->
                                <div id="csvPreviewWrap" style="display:none; margin-top:1rem;">
                                    <table style="width:100%; border-collapse:collapse; font-size:0.85rem;">
                                        <thead>
                                            <tr style="border-bottom:2px solid var(--border-color);">
                                                <th
                                                    style="padding:0.5rem 0.4rem; text-align:left; color:var(--text-muted); font-weight:600;">
                                                    File</th>
                                                <th
                                                    style="padding:0.5rem 0.4rem; text-align:left; color:var(--text-muted); font-weight:600;">
                                                    Gán Trạm</th>
                                                <th style="width:36px;"></th>
                                            </tr>
                                        </thead>
                                        <tbody id="csvFileTableBody"></tbody>
                                    </table>

                                    <label style="display:inline-flex; align-items:center; gap:0.35rem;
                                                  margin-top:0.6rem; cursor:pointer; font-size:0.8rem;
                                                  color:var(--primary-color); font-weight:600;">
                                        <i class="fa-solid fa-plus"></i> Thêm file khác
                                        <input type="file" accept=".csv" multiple style="display:none;"
                                            onchange="csvHandlePick(this.files)">
                                    </label>

                                    <!-- Step 3: Confirm Form -->
                                    <form id="csvConfirmForm" action="UploadCsvServlet" method="POST"
                                        enctype="multipart/form-data" onsubmit="return csvBuildSubmit(event)">
                                        <div id="csvHiddenInputs"></div>
                                        <button type="submit" id="csvConfirmBtn" class="btn btn-primary btn-block"
                                            disabled
                                            style="margin-top:0.9rem; background:var(--success-color); opacity:0.45; cursor:not-allowed;">
                                            <i class="fa-solid fa-database"></i> Xác nhận nạp vào Database
                                        </button>
                                        <p id="csvHint"
                                            style="font-size:0.77rem; color:var(--text-muted); text-align:center; margin:0.35rem 0 0;">
                                            Gán trạm cho tất cả file để kích hoạt nút xác nhận.
                                        </p>
                                    </form>
                                </div>

                                <!-- Station list for JS -->
                                <script>
                                    var CSV_STATIONS = [
                                        <c:forEach var="s" items="${stationList}" varStatus="st">
                                            {id:${s.stationID},name:"${s.stationName}",region:"${s.region}"}${!st.last ? "," : ""}
                                        </c:forEach>
                                    ];
                                </script>
                            </div>
                        </div>

                        <!-- Recent Logs Table -->
                        <div class="card">
                            <div class="d-flex justify-between align-center mb-4">
                                <h3 class="card-title" style="margin: 0;">Recent Forecast Logs</h3>
                                <a href="AdminServlet?action=forecastLogs" class="btn btn-outline"
                                    style="padding: 0.25rem 0.75rem; font-size: 0.8rem;">View All</a>
                            </div>
                            <div class="table-responsive">
                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Station</th>
                                            <th>Target Month</th>
                                            <th>Prediction</th>
                                            <th>Risk Level</th>
                                            <th>Generated At</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${empty recentLogs}">
                                                <tr>
                                                    <td colspan="6"
                                                        style="text-align:center; color: var(--text-muted);">Chưa có dữ
                                                        liệu forecast</td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="log" items="${recentLogs}">
                                                    <tr>
                                                        <td>${log.forecastID}</td>
                                                        <td>Station ${log.stationID}</td>
                                                        <td>${log.forecastMonth}</td>
                                                        <td>${log.predictedRainfall}mm</td>
                                                        <td>${log.riskLevel}</td>
                                                        <td>${log.createdAt}</td>
                                                    </tr>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 MANAGE USERS
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'manageUsers'}">

                        <!-- Create User Form -->
                        <div class="card mb-4"
                            style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Tạo User mới</h3>
                            <form action="AdminServlet" method="POST"
                                style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="createUser">
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Username</label>
                                    <input type="text" name="username" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                </div>
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Email</label>
                                    <input type="email" name="email" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                </div>
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Password</label>
                                    <input type="text" name="password" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                </div>
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Role</label>
                                    <select name="role" class="form-control"
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                        <option value="Customer">Customer</option>
                                        <option value="Admin">Admin</option>
                                    </select>
                                </div>
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Tier</label>
                                    <select name="tier" class="form-control"
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                        <option value="Free">Free</option>
                                        <option value="Pro">Pro</option>
                                    </select>
                                </div>
                                <button type="submit" class="btn btn-success"
                                    style="padding:0.4rem 1.2rem; background:var(--success-color, #10b981); color:white; border:none; border-radius:6px; margin-bottom:1px;">
                                    <i class="fa-solid fa-plus"></i> Add User
                                </button>
                            </form>
                        </div>

                        <div class="card">
                            <h3 class="card-title mb-4">Danh sách Users (${userList.size()} tài khoản)</h3>
                            <div class="table-responsive">
                                <!-- Define forms outside the table -->
                                <c:forEach var="u" items="${userList}">
                                    <form id="form_user_${u.userID}" action="AdminServlet" method="POST">
                                        <input type="hidden" name="action" value="updateUser">
                                        <input type="hidden" name="userId" value="${u.userID}">
                                    </form>
                                </c:forEach>

                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th style="width:5%;">ID</th>
                                            <th style="width:20%;">Username</th>
                                            <th style="width:25%;">Email</th>
                                            <th style="width:15%;">Role</th>
                                            <th style="width:15%;">Tier</th>
                                            <th style="width:10%;">Expiry</th>
                                            <th style="width:10%;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="u" items="${userList}">
                                            <tr>
                                                <td>${u.userID}</td>
                                                <td>
                                                    <input form="form_user_${u.userID}" type="text" name="username"
                                                        value="${u.username}" class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; font-weight:600; width:100%;"
                                                        required>
                                                </td>
                                                <td>
                                                    <input form="form_user_${u.userID}" type="email" name="email"
                                                        value="${u.email}" class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100%;"
                                                        required>
                                                </td>
                                                <td>
                                                    <select form="form_user_${u.userID}" name="role"
                                                        class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        <option value="Customer" ${u.role=='Customer' ? 'selected' : ''
                                                            }>Customer</option>
                                                        <option value="Admin" ${u.role=='Admin' ? 'selected' : '' }>
                                                            Admin</option>
                                                    </select>
                                                </td>
                                                <td>
                                                    <select form="form_user_${u.userID}" name="tier"
                                                        class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        <option value="Free" ${u.tier=='Free' ? 'selected' : '' }>Free
                                                        </option>
                                                        <option value="Pro" ${u.tier=='Pro' ? 'selected' : '' }>Pro
                                                        </option>
                                                    </select>
                                                </td>
                                                <td>
                                                    <input form="form_user_${u.userID}" type="date" name="expiryDate"
                                                        value="${u.expiryDate}" class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                </td>
                                                <td style="display:flex; gap:0.5rem; align-items:center;">
                                                    <button form="form_user_${u.userID}" type="submit"
                                                        class="btn btn-primary"
                                                        style="padding:0.3rem 0.6rem; font-size:0.8rem;">
                                                        <i class="fa-solid fa-save"></i> Save
                                                    </button>
                                                    <form action="AdminServlet" method="POST" style="margin:0;"
                                                        onsubmit="return confirm('Bạn có chắc chắn muốn xoá user này?');">
                                                        <input type="hidden" name="action" value="deleteUser">
                                                        <input type="hidden" name="userId" value="${u.userID}">
                                                        <button type="submit" class="btn btn-danger"
                                                            style="padding:0.3rem 0.6rem; font-size:0.8rem; background:var(--danger-color, #ef4444); color:white; border:none; border-radius:4px;">
                                                            <i class="fa-solid fa-trash"></i> Del
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 MANAGE ORDERS
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'manageOrders'}">
                        <!-- Filter Orders -->
                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Lọc Đơn Hàng</h3>
                            <form action="AdminServlet" method="GET" style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="manageOrders">
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Trạng Thái</label>
                                    <select name="status" class="form-control" style="padding:0.4rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:200px;">
                                        <option value="">-- Tất cả trạng thái --</option>
                                        <option value="Completed" ${selectedStatus == 'Completed' ? 'selected' : ''}>Completed</option>
                                        <option value="Pending" ${selectedStatus == 'Pending' ? 'selected' : ''}>Pending</option>
                                        <option value="Cancelled" ${selectedStatus == 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                                    </select>
                                </div>
                                <div>
                                    <button type="submit" class="btn btn-primary" style="padding:0.4rem 1rem;"><i class="fa-solid fa-filter"></i> Lọc</button>
                                </div>
                            </form>
                        </div>

                        <div class="card">
                            <h3 class="card-title mb-4">Danh sách Orders (${orderList.size()} đơn)</h3>

                            <!-- Search -->
                            <div style="margin-bottom:1rem;">
                                <input type="text" id="orderSearchInput" placeholder="Tìm kiếm theo ID, Transaction, Voucher..."
                                    oninput="filterOrderTable()"
                                    style="padding:0.5rem 1rem; border:1px solid var(--border-color); border-radius:8px; width:100%; max-width:400px; background:var(--bg-white); color:var(--text-main);">
                            </div>

                            <!-- External forms for inline editing -->
                            <c:forEach var="o" items="${orderList}">
                                <form id="form_order_${o.orderID}" action="AdminServlet" method="POST">
                                    <input type="hidden" name="action" value="updateOrder">
                                    <input type="hidden" name="orderId" value="${o.orderID}">
                                </form>
                            </c:forEach>

                            <div class="table-responsive">
                                <table class="admin-table" id="orderTable">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>UserID</th>
                                            <th>Amount (₫)</th>
                                            <th>Original (₫)</th>
                                            <th>Status</th>
                                            <th>Package</th>
                                            <th>Voucher</th>
                                            <th>Transaction</th>
                                            <th>Payment Ref</th>
                                            <th>Order Date</th>
                                            <th>Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${empty orderList}">
                                                <tr>
                                                    <td colspan="11"
                                                        style="text-align:center; color: var(--text-muted);">Chưa có đơn
                                                        hàng</td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="o" items="${orderList}">
                                                    <tr>
                                                        <td>${o.orderID}</td>
                                                        <td>${o.userID}</td>
                                                        <td>
                                                            <input form="form_order_${o.orderID}" type="number" step="0.01"
                                                                name="amount" value="${o.amount}"
                                                                class="form-control"
                                                                style="padding:0.25rem 0.4rem; width:100px; font-size:0.8rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td>
                                                            <input form="form_order_${o.orderID}" type="number" step="0.01"
                                                                name="originalAmount" value="${o.originalAmount}"
                                                                placeholder="—"
                                                                class="form-control"
                                                                style="padding:0.25rem 0.4rem; width:100px; font-size:0.8rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td>
                                                            <select form="form_order_${o.orderID}" name="status"
                                                                class="form-control"
                                                                style="padding:0.25rem; height:auto; font-size:0.8rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                                <option value="Completed" ${o.status == 'Completed' ? 'selected' : ''}>Completed</option>
                                                                <option value="Pending" ${o.status == 'Pending' ? 'selected' : ''}>Pending</option>
                                                                <option value="Cancelled" ${o.status == 'Cancelled' ? 'selected' : ''}>Cancelled</option>
                                                            </select>
                                                        </td>
                                                        <td>
                                                            <input form="form_order_${o.orderID}" type="number"
                                                                name="packageId" value="${o.packageId}"
                                                                class="form-control"
                                                                style="padding:0.25rem 0.4rem; width:60px; font-size:0.8rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td>
                                                            <input form="form_order_${o.orderID}" type="text"
                                                                name="voucherCode" value="${o.voucherCode}"
                                                                placeholder="—"
                                                                class="form-control"
                                                                style="padding:0.25rem 0.4rem; width:90px; font-size:0.8rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td style="font-size:0.8rem; max-width:120px; overflow:hidden; text-overflow:ellipsis;" title="${o.transactionCode}">${o.transactionCode}</td>
                                                        <td style="font-size:0.8rem; max-width:120px; overflow:hidden; text-overflow:ellipsis;" title="${o.paymentReference}">${o.paymentReference}</td>
                                                        <td style="font-size:0.8rem; white-space:nowrap;">${o.orderDate}</td>
                                                        <td style="display:flex; gap:0.3rem; align-items:center;">
                                                            <button type="submit" form="form_order_${o.orderID}"
                                                                class="btn btn-primary"
                                                                style="padding:0.25rem 0.5rem; font-size:0.75rem;">
                                                                <i class="fa-solid fa-save"></i> Save
                                                            </button>
                                                            <form action="AdminServlet" method="POST" style="margin:0;"
                                                                onsubmit="return confirm('Xoá order #${o.orderID}?');">
                                                                <input type="hidden" name="action" value="deleteOrder">
                                                                <input type="hidden" name="orderId" value="${o.orderID}">
                                                                <button type="submit" class="btn"
                                                                    style="padding:0.25rem 0.5rem; font-size:0.75rem; background:var(--danger-color); color:white; border:none; border-radius:4px;">
                                                                    <i class="fa-solid fa-trash"></i>
                                                                </button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <script>
                            function filterOrderTable() {
                                var q = document.getElementById('orderSearchInput').value.toLowerCase();
                                var rows = document.querySelectorAll('#orderTable tbody tr');
                                rows.forEach(function(row) {
                                    row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
                                });
                            }
                        </script>
                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 MANAGE STATIONS
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'manageStations'}">

                        <!-- Create Station Form -->
                        <div class="card mb-4"
                            style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Tạo Trạm mới</h3>
                            <form action="AdminServlet" method="POST"
                                style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="createStation">
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Station
                                        ID</label>
                                    <input type="number" name="stationId" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color); width:100px;">
                                </div>
                                <div style="flex-grow:1;">
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Station
                                        Name</label>
                                    <input type="text" name="stationName" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color); width:100%;">
                                </div>
                                <div>
                                    <label
                                        style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Region</label>
                                    <select name="region" class="form-control"
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                        <option value="North">North</option>
                                        <option value="Central">Central</option>
                                        <option value="South">South</option>
                                    </select>
                                </div>
                                <button type="submit" class="btn btn-success"
                                    style="padding:0.4rem 1.2rem; background:var(--success-color, #10b981); color:white; border:none; border-radius:6px; margin-bottom:1px;">
                                    <i class="fa-solid fa-plus"></i> Add Station
                                </button>
                            </form>
                        </div>

                        <div class="card">
                            <h3 class="card-title mb-4">Danh sách Stations (${stationList.size()} trạm)</h3>
                            <div class="table-responsive">
                                <!-- Define forms outside the table -->
                                <c:forEach var="s" items="${stationList}">
                                    <form id="form_station_${s.stationID}" action="AdminServlet" method="POST">
                                        <input type="hidden" name="action" value="updateStation">
                                        <input type="hidden" name="stationId" value="${s.stationID}">
                                    </form>
                                </c:forEach>

                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th style="width:10%;">ID</th>
                                            <th style="width:40%;">Station Name</th>
                                            <th style="width:30%;">Region</th>
                                            <th style="width:20%;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="s" items="${stationList}">
                                            <tr>
                                                <td>${s.stationID}</td>
                                                <td>
                                                    <input form="form_station_${s.stationID}" type="text"
                                                        name="stationName" value="${s.stationName}" class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100%;">
                                                </td>
                                                <td>
                                                    <select form="form_station_${s.stationID}" name="region"
                                                        class="form-control"
                                                        style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100%;">
                                                        <option value="North" ${s.region=='North' ? 'selected' : '' }>
                                                            North</option>
                                                        <option value="Central" ${s.region=='Central' ? 'selected' : ''
                                                            }>Central</option>
                                                        <option value="South" ${s.region=='South' ? 'selected' : '' }>
                                                            South</option>
                                                    </select>
                                                </td>
                                                <td style="display:flex; gap:0.5rem; align-items:center;">
                                                    <button form="form_station_${s.stationID}" type="submit"
                                                        class="btn btn-primary"
                                                        style="padding:0.3rem 0.6rem; font-size:0.8rem;">
                                                        <i class="fa-solid fa-save"></i> Save
                                                    </button>
                                                    <form action="AdminServlet" method="POST" style="margin:0;"
                                                        onsubmit="return confirm('Bạn có chắc chắn muốn xoá trạm này? Nếu Database có trigger, RainfallData và ForecastLogs của trạm sẽ tự bị xoá.');">
                                                        <input type="hidden" name="action" value="deleteStation">
                                                        <input type="hidden" name="stationId" value="${s.stationID}">
                                                        <button type="submit" class="btn btn-danger"
                                                            style="padding:0.3rem 0.6rem; font-size:0.8rem; background:var(--danger-color, #ef4444); color:white; border:none; border-radius:4px;">
                                                            <i class="fa-solid fa-trash"></i> Del
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 RAINFALL DATA
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'rainfallData'}">
                        <!-- Filter by Station, Year, Month -->
                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Lọc Dữ Liệu Lượng Mưa</h3>
                            <form action="AdminServlet" method="GET"
                                style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="rainfallData">
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Chọn Trạm</label>
                                    <select name="stationId" class="form-control" style="padding:0.4rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:200px;">
                                        <option value="">-- Tất cả Trạm --</option>
                                        <c:forEach var="s" items="${stationList}">
                                            <option value="${s.stationID}" ${selectedStationId==s.stationID ? 'selected' : '' }>${s.stationName} (${s.region})</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Từ ngày</label>
                                    <input type="date" name="startDate" value="${selectedStartDate}" class="form-control" style="padding:0.4rem; border-radius:4px; border:1px solid var(--border-color); width:140px;">
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Đến ngày</label>
                                    <input type="date" name="endDate" value="${selectedEndDate}" class="form-control" style="padding:0.4rem; border-radius:4px; border:1px solid var(--border-color); width:140px;">
                                </div>
                                <div>
                                    <button type="submit" class="btn btn-primary" style="padding:0.4rem 1rem;"><i class="fa-solid fa-filter"></i> Lọc</button>
                                </div>
                            </form>
                        </div>

                        <!-- Create Rainfall Data -->
                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Thêm Dữ Liệu Mới</h3>
                            <form action="AdminServlet" method="POST"
                                style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="createRainfallData">
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Trạm</label>
                                    <select name="stationId" class="form-control" required style="padding:0.4rem; border-radius:6px; border:1px solid var(--border-color); width:200px;">
                                        <c:forEach var="s" items="${stationList}">
                                            <option value="${s.stationID}">${s.stationName} (${s.region})</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Ngày Đo (YYYY-MM-DD)</label>
                                    <input type="date" name="measureDate" class="form-control" required style="padding:0.4rem; border-radius:6px; border:1px solid var(--border-color);">
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Lượng Mưa (mm)</label>
                                    <input type="number" step="0.1" name="rainfallMM" class="form-control" required style="padding:0.4rem; border-radius:6px; border:1px solid var(--border-color); width:120px;">
                                </div>
                                <div>
                                    <button type="submit" class="btn btn-success" style="padding:0.4rem 1.2rem; background:var(--success-color, #10b981); color:white; border:none; border-radius:6px;">
                                        <i class="fa-solid fa-plus"></i> Thêm Dữ Liệu
                                    </button>
                                </div>
                            </form>
                        </div>

                        <div class="card">
                            <h3 class="card-title mb-4">Dữ liệu lượng mưa (${rainfallList.size()} bản ghi)</h3>
                            <div class="table-responsive">
                                <!-- Define forms outside the table for edit -->
                                <c:forEach var="r" items="${rainfallList}">
                                    <form id="form_rainfall_${r.logID}" action="AdminServlet" method="POST">
                                        <input type="hidden" name="action" value="updateRainfallData">
                                        <input type="hidden" name="logId" value="${r.logID}">
                                    </form>
                                </c:forEach>

                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th style="width:10%;">LogID</th>
                                            <th style="width:30%;">Station</th>
                                            <th style="width:25%;">Measure Date</th>
                                            <th style="width:15%;">Rainfall (mm)</th>
                                            <th style="width:20%;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${empty rainfallList}">
                                                <tr>
                                                    <td colspan="5"
                                                        style="text-align:center; color: var(--text-muted);">Không có dữ
                                                        liệu</td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="r" items="${rainfallList}">
                                                    <tr>
                                                        <td>${r.logID}</td>
                                                        <td>
                                                            <select form="form_rainfall_${r.logID}" name="stationId" class="form-control" style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100%;">
                                                                <c:forEach var="s" items="${stationList}">
                                                                    <option value="${s.stationID}" ${r.stationID == s.stationID ? 'selected' : ''}>${s.stationName}</option>
                                                                </c:forEach>
                                                            </select>
                                                        </td>
                                                        <td>
                                                            <input form="form_rainfall_${r.logID}" type="date" name="measureDate" value="${r.measureDate}" class="form-control" style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100%;" required>
                                                        </td>
                                                        <td>
                                                            <input form="form_rainfall_${r.logID}" type="number" step="0.1" name="rainfallMM" value="${r.rainfallMM}" class="form-control" style="padding:0.3rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:100px; font-weight:600;" required>
                                                        </td>
                                                        <td style="display:flex; gap:0.5rem; align-items:center;">
                                                            <button form="form_rainfall_${r.logID}" type="submit" class="btn btn-primary" style="padding:0.3rem 0.6rem; font-size:0.8rem;">
                                                                <i class="fa-solid fa-save"></i> Save
                                                            </button>
                                                            <form action="AdminServlet" method="POST" style="margin:0;" onsubmit="return confirm('Bạn có chắc chắn muốn xoá dữ liệu này?');">
                                                                <input type="hidden" name="action" value="deleteRainfallData">
                                                                <input type="hidden" name="logId" value="${r.logID}">
                                                                <button type="submit" class="btn btn-danger" style="padding:0.3rem 0.6rem; font-size:0.8rem; background:var(--danger-color, #ef4444); color:white; border:none; border-radius:4px;">
                                                                    <i class="fa-solid fa-trash"></i> Del
                                                                </button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                    <!-- ═══════════════════════════════════════════════════
                 FORECAST LOGS
                 ═══════════════════════════════════════════════════ -->
                    <c:if test="${adminPage == 'forecastLogs'}">
                        <!-- Filter Forecast Logs -->
                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Lọc Dữ Liệu Dự Báo</h3>
                            <form action="AdminServlet" method="GET" style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="forecastLogs">
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Trạm</label>
                                    <select name="stationId" class="form-control" style="padding:0.4rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:150px;">
                                        <option value="">-- Tất cả --</option>
                                        <c:forEach var="s" items="${stationList}">
                                            <option value="${s.stationID}" ${selectedStationId==s.stationID ? 'selected' : '' }>${s.stationName}</option>
                                        </c:forEach>
                                    </select>
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Mức Cảnh Báo</label>
                                    <select name="riskLevel" class="form-control" style="padding:0.4rem; background:var(--bg-white); color:var(--text-main); border:1px solid var(--border-color); border-radius:4px; width:150px;">
                                        <option value="">-- Tất cả --</option>
                                        <option value="Thấp" ${selectedRiskLevel == 'Thấp' ? 'selected' : '' }>Thấp</option>
                                        <option value="Trung Bình" ${selectedRiskLevel == 'Trung Bình' ? 'selected' : '' }>Trung Bình</option>
                                        <option value="Lớn" ${selectedRiskLevel == 'Lớn' ? 'selected' : '' }>Mưa Lớn</option>
                                        <option value="Nguy" ${selectedRiskLevel == 'Nguy' ? 'selected' : '' }>Nguy Hiểm</option>
                                    </select>
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Tháng dự báo</label>
                                    <input type="month" name="forecastMonth" value="${selectedForecastMonth}" class="form-control" style="padding:0.4rem; border-radius:4px; border:1px solid var(--border-color);">
                                </div>
                                <div>
                                    <button type="submit" class="btn btn-primary" style="padding:0.4rem 1rem;"><i class="fa-solid fa-filter"></i> Lọc</button>
                                </div>
                            </form>
                        </div>

                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Biểu đồ So Sánh Dự Đoán vs Thực Tế</h3>
                            <canvas id="forecastComparisonChart" height="80"></canvas>
                        </div>

                        <div class="card">
                            <h3 class="card-title mb-4">Tất cả Forecast Logs (${forecastLogList.size()} bản ghi)</h3>
                            <div class="table-responsive">
                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Station</th>
                                            <th>Forecast Month</th>
                                            <th>Predicted</th>
                                            <th>Actual</th>
                                            <th>Diff %</th>
                                            <th>Risk Level</th>
                                            <th>Created At</th>
                                            <th style="width:10%;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${empty forecastLogList}">
                                                <tr>
                                                    <td colspan="6"
                                                        style="text-align:center; color: var(--text-muted);">Chưa có log
                                                        dự báo</td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="log" items="${forecastLogList}">
                                                    <tr>
                                                        <td>${log.forecastID}</td>
                                                        <td>
                                                            <c:forEach var="s" items="${stationList}">
                                                                <c:if test="${s.stationID == log.stationID}">
                                                                    ${s.stationName}</c:if>
                                                            </c:forEach>
                                                        </td>
                                                        <td>${log.forecastMonth}</td>
                                                        <td style="font-weight:600;">${log.predictedRainfall} mm</td>
                                                        <c:set var="actualVal" value="${actualMap[log.forecastID]}" />
                                                        <td style="font-weight:600; color:#10b981;">
                                                            ${actualVal != null && actualVal > 0 ? String.format("%.1f mm", actualVal) : '--'}
                                                        </td>
                                                        <td style="font-weight:600;">
                                                            <c:choose>
                                                                <c:when test="${actualVal != null && actualVal > 0}">
                                                                    <c:set var="diff" value="${Math.abs(log.predictedRainfall - actualVal) / actualVal * 100}" />
                                                                    <span style="color: ${diff > 20 ? 'var(--danger-color)' : 'var(--success-color)'};">
                                                                        ${String.format("%.1f", diff)}%
                                                                    </span>
                                                                </c:when>
                                                                <c:otherwise>--</c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td>
                                                            <c:set var="badgeColor" value="var(--success-color)" />
                                                            <c:if
                                                                test="${log.riskLevel.contains('lớn') || log.riskLevel.contains('Mưa')}">
                                                                <c:set var="badgeColor" value="#f59e0b" />
                                                            </c:if>
                                                            <c:if
                                                                test="${log.riskLevel.contains('ngập') || log.riskLevel.contains('Nguy')}">
                                                                <c:set var="badgeColor" value="var(--danger-color)" />
                                                            </c:if>
                                                            <span class="badge"
                                                                style="padding:0.2rem 0.5rem; border-radius:4px; font-size:0.75rem; background-color: ${badgeColor}; color:white;">
                                                                ${log.riskLevel}
                                                            </span>
                                                        </td>
                                                        <td>${log.createdAt}</td>
                                                        <td style="text-align:center;">
                                                            <form action="AdminServlet" method="POST" style="margin:0;"
                                                                onsubmit="return confirm('Xoá bản ghi dự báo này?');">
                                                                <input type="hidden" name="action"
                                                                    value="deleteForecastLog">
                                                                <input type="hidden" name="forecastId"
                                                                    value="${log.forecastID}">
                                                                <button type="submit" class="btn btn-danger"
                                                                    style="padding:0.25rem 0.5rem; font-size:0.75rem; background:var(--danger-color, #ef4444); color:white; border:none; border-radius:4px;">
                                                                    <i class="fa-solid fa-trash"></i>
                                                                </button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
                        <script>
                            document.addEventListener("DOMContentLoaded", function () {
                                var ctx = document.getElementById('forecastComparisonChart');
                                if (ctx) {
                                    var labels = [];
                                    var predictedData = [];
                                    var actualData = [];

                                    <c:forEach var="log" items="${forecastLogList}">
                                        <c:set var="actualVal" value="${actualMap[log.forecastID]}" />
                                        labels.push("${log.forecastMonth}");
                                        predictedData.push(${log.predictedRainfall});
                                        actualData.push(${actualVal != null ? actualVal : 0});
                                    </c:forEach>

                                    new Chart(ctx, {
                                        type: 'bar',
                                        data: {
                                            labels: labels,
                                            datasets: [
                                                { label: 'Predicted (mm)', data: predictedData, backgroundColor: '#6366f1' },
                                                { label: 'Actual (mm)', data: actualData, backgroundColor: '#10b981' }
                                            ]
                                        },
                                        options: { responsive: true, scales: { y: { beginAtZero: true } } }
                                    });
                                }
                            });
                        </script>
                    </c:if>

                    <%-- ═══════════════════════════════════════════════════
                         USER FEEDBACK (Admin)
                         ═══════════════════════════════════════════════════ --%>
                    <c:if test="${adminPage == 'feedback'}">

                        <%-- KPI Row --%>
                        <div class="grid-4 mb-4">
                            <div class="card" style="border-left:4px solid var(--primary-color);">
                                <h3 class="card-title text-muted" style="display:flex;justify-content:space-between;">
                                    <span>Tổng Feedback</span><i class="fa-solid fa-comment-dots" style="color:var(--primary-color);"></i>
                                </h3>
                                <p style="font-size:2rem;font-weight:700;margin:0;">${feedbackList.size()}</p>
                            </div>
                            <div class="card" style="border-left:4px solid #f59e0b;">
                                <h3 class="card-title text-muted" style="display:flex;justify-content:space-between;">
                                    <span>Chưa Đọc (New)</span><i class="fa-solid fa-envelope" style="color:#f59e0b;"></i>
                                </h3>
                                <p style="font-size:2rem;font-weight:700;margin:0;color:#b45309;">${newFeedbackCount}</p>
                            </div>
                        </div>

                        <%-- Filter bar --%>
                        <div class="card mb-4">
                            <form method="GET" action="AdminServlet" style="display:flex;gap:1rem;align-items:flex-end;flex-wrap:wrap;">
                                <input type="hidden" name="action" value="feedback">
                                <div>
                                    <label style="font-size:0.85rem;color:var(--text-muted);display:block;margin-bottom:0.4rem;">Lọc theo trạng thái</label>
                                    <select name="statusFilter" class="form-control" style="width:180px;">
                                        <option value="">Tất cả</option>
                                        <option value="New"      ${selectedStatusFilter == 'New'      ? 'selected' : ''}>🔵 New</option>
                                        <option value="Read"     ${selectedStatusFilter == 'Read'     ? 'selected' : ''}>🟠 Read</option>
                                        <option value="Resolved" ${selectedStatusFilter == 'Resolved' ? 'selected' : ''}>🟢 Resolved</option>
                                    </select>
                                </div>
                                <button type="submit" class="btn btn-primary"><i class="fa-solid fa-filter"></i> Lọc</button>
                                <a href="AdminServlet?action=feedback" class="btn btn-outline">Xoá lọc</a>
                            </form>
                        </div>

                        <%-- Feedback Table --%>
                        <div class="card" style="overflow-x:auto;">
                            <h3 class="card-title mb-4">
                                <i class="fa-solid fa-table-list"></i> Danh sách Feedback
                            </h3>
                            <c:choose>
                                <c:when test="${empty feedbackList}">
                                    <div style="text-align:center;padding:3rem;color:var(--text-muted);">
                                        <i class="fa-regular fa-comment" style="font-size:3rem;opacity:0.3;margin-bottom:1rem;display:block;"></i>
                                        <p>Không có feedback nào.</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <table class="admin-table" style="border-collapse:collapse;">
                                        <thead>
                                            <tr style="border-bottom:2px solid var(--border-color);">
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">#</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Người gửi</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Loại</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Tiêu đề</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Nội dung</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Trạng thái</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Ngày gửi</th>
                                                <th style="padding:12px 14px;font-size:0.78rem;font-weight:600;color:var(--text-muted);">Hành động</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="fb" items="${feedbackList}">
                                                <tr style="border-bottom:1px solid var(--border-color);">
                                                    <td style="padding:13px 14px;font-size:0.8rem;color:var(--text-muted);">#${fb.feedbackID}</td>
                                                    <td style="padding:13px 14px;font-weight:600;">${fb.username}</td>
                                                    <td style="padding:13px 14px;">
                                                        <span style="background:rgba(14,165,233,0.10);color:var(--primary-color);padding:2px 8px;border-radius:4px;font-size:0.74rem;font-weight:600;">${fb.category}</span>
                                                    </td>
                                                    <td style="padding:13px 14px;font-weight:500;max-width:200px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" title="${fb.subject}">${fb.subject}</td>
                                                    <td style="padding:13px 14px;font-size:0.85rem;color:var(--text-muted);max-width:220px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;" title="${fb.content}">${fb.content}</td>
                                                    <td style="padding:13px 14px;">
                                                        <c:choose>
                                                            <c:when test="${fb.status == 'New'}">
                                                                <span style="background:rgba(99,102,241,0.12);color:#4f46e5;padding:3px 10px;border-radius:20px;font-size:0.75rem;font-weight:600;">New</span>
                                                            </c:when>
                                                            <c:when test="${fb.status == 'Read'}">
                                                                <span style="background:rgba(245,158,11,0.12);color:#b45309;padding:3px 10px;border-radius:20px;font-size:0.75rem;font-weight:600;">Read</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span style="background:rgba(16,185,129,0.12);color:#059669;padding:3px 10px;border-radius:20px;font-size:0.75rem;font-weight:600;">Resolved</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                    <td style="padding:13px 14px;font-size:0.82rem;color:var(--text-muted);">${fb.createdAt}</td>
                                                    <td style="padding:13px 14px;">
                                                        <div style="display:flex;gap:0.5rem;align-items:center;">
                                                            <%-- View/Edit expand --%>
                                                            <button type="button"
                                                                onclick="toggleFbEdit(${fb.feedbackID})"
                                                                class="btn btn-outline"
                                                                style="padding:4px 10px;font-size:0.8rem;"
                                                                title="Xem & cập nhật">
                                                                <i class="fa-solid fa-pen-to-square"></i>
                                                            </button>
                                                            <%-- Delete --%>
                                                            <form action="AdminServlet" method="POST" style="display:inline;"
                                                                  onsubmit="return confirm('Xoá feedback #${fb.feedbackID}?');">
                                                                <input type="hidden" name="action" value="deleteFeedback">
                                                                <input type="hidden" name="feedbackId" value="${fb.feedbackID}">
                                                                <button type="submit" class="btn btn-outline"
                                                                    style="padding:4px 10px;font-size:0.8rem;color:var(--danger-color);" title="Xoá">
                                                                    <i class="fa-solid fa-trash"></i>
                                                                </button>
                                                            </form>
                                                        </div>

                                                        <%-- Inline update form (collapsible) --%>
                                                        <div id="fb-edit-${fb.feedbackID}" style="display:none;margin-top:0.8rem;padding:0.8rem;background:var(--bg-light);border-radius:8px;border:1px solid var(--border-color);">
                                                            <p style="font-size:0.82rem;color:var(--text-muted);margin-bottom:0.6rem;white-space:pre-wrap;">${fb.content}</p>
                                                            <form action="AdminServlet" method="POST">
                                                                <input type="hidden" name="action" value="updateFeedback">
                                                                <input type="hidden" name="feedbackId" value="${fb.feedbackID}">
                                                                <div style="display:flex;gap:0.6rem;align-items:flex-end;flex-wrap:wrap;">
                                                                    <div>
                                                                        <label style="font-size:0.78rem;color:var(--text-muted);display:block;margin-bottom:3px;">Trạng thái</label>
                                                                        <select name="status" class="form-control" style="width:130px;font-size:0.85rem;">
                                                                            <option value="New"      ${fb.status == 'New'      ? 'selected' : ''}>New</option>
                                                                            <option value="Read"     ${fb.status == 'Read'     ? 'selected' : ''}>Read</option>
                                                                            <option value="Resolved" ${fb.status == 'Resolved' ? 'selected' : ''}>Resolved</option>
                                                                        </select>
                                                                    </div>
                                                                    <div style="flex:1;min-width:160px;">
                                                                        <label style="font-size:0.78rem;color:var(--text-muted);display:block;margin-bottom:3px;">Ghi chú Admin</label>
                                                                        <input type="text" name="adminNote" class="form-control"
                                                                               value="${fb.adminNote}"
                                                                               placeholder="Ghi chú..."
                                                                               style="font-size:0.85rem;">
                                                                    </div>
                                                                    <button type="submit" class="btn btn-primary" style="padding:6px 14px;font-size:0.85rem;">
                                                                        <i class="fa-solid fa-floppy-disk"></i> Lưu
                                                                    </button>
                                                                </div>
                                                            </form>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <script>
                            function toggleFbEdit(id) {
                                var el = document.getElementById('fb-edit-' + id);
                                el.style.display = el.style.display === 'none' ? 'block' : 'none';
                            }
                        </script>

                    </c:if>

                    <%-- ═══════════════════════════════════════════════════
                     MANAGE VOUCHERS
                     ═══════════════════════════════════════════════════ --%>
                    <c:if test="${adminPage == 'manageVouchers'}">

                        <%-- Create Voucher Form --%>
                        <div class="card mb-4" style="background:var(--bg-white); padding:1.5rem; border-radius:12px; border:1px solid var(--border-color);">
                            <h3 class="card-title mb-3">Tạo Mã Giảm Giá Mới</h3>
                            <form action="AdminServlet" method="POST" style="display:flex; gap:1rem; align-items:flex-end; flex-wrap:wrap;">
                                <input type="hidden" name="action" value="createVoucher">
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Mã Code</label>
                                    <div style="display:flex; gap:0.4rem;">
                                        <input type="text" name="code" id="voucherCodeInput" class="form-control" required
                                            placeholder="VD: SALE20" maxlength="20"
                                            style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color); text-transform:uppercase; width:160px;">
                                        <button type="button" onclick="generateVoucherCode()" class="btn btn-outline"
                                            style="padding:0.4rem 0.7rem; font-size:0.78rem; white-space:nowrap;"
                                            title="Tự động tạo mã ngẫu nhiên">
                                            <i class="fa-solid fa-shuffle"></i> Auto
                                        </button>
                                    </div>
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Giảm (%)</label>
                                    <input type="number" name="discountPct" class="form-control" required min="1" max="100" value="10"
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color); width:90px;">
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Số lượt tối đa</label>
                                    <input type="number" name="maxUsage" class="form-control" required min="1" value="100"
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color); width:100px;">
                                </div>
                                <div>
                                    <label style="font-size:0.8rem; font-weight:600; color:var(--text-muted); display:block; margin-bottom:0.3rem;">Hạn sử dụng</label>
                                    <input type="date" name="expiryDate" class="form-control" required
                                        style="padding:0.4rem 0.8rem; border-radius:6px; border:1px solid var(--border-color);">
                                </div>
                                <button type="submit" class="btn btn-success"
                                    style="padding:0.4rem 1.2rem; background:var(--success-color, #10b981); color:white; border:none; border-radius:6px; margin-bottom:1px;">
                                    <i class="fa-solid fa-plus"></i> Tạo Voucher
                                </button>
                            </form>
                        </div>

                        <%-- Voucher List Table --%>
                        <div class="card">
                            <h3 class="card-title mb-4">Danh sách Voucher (${voucherList.size()} mã)</h3>
                            <div class="table-responsive">
                                <%-- Define forms outside the table --%>
                                <c:forEach var="vc" items="${voucherList}">
                                    <form id="form_voucher_${vc.voucherID}" action="AdminServlet" method="POST">
                                        <input type="hidden" name="action" value="updateVoucher">
                                        <input type="hidden" name="voucherId" value="${vc.voucherID}">
                                    </form>
                                </c:forEach>

                                <table class="admin-table">
                                    <thead>
                                        <tr>
                                            <th style="width:5%;">ID</th>
                                            <th style="width:15%;">Code</th>
                                            <th style="width:10%;">Giảm (%)</th>
                                            <th style="width:12%;">Lượt dùng</th>
                                            <th style="width:13%;">Hạn sử dụng</th>
                                            <th style="width:10%;">Trạng thái</th>
                                            <th style="width:8%;">Active</th>
                                            <th style="width:12%;">Ngày tạo</th>
                                            <th style="width:15%;">Action</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:choose>
                                            <c:when test="${empty voucherList}">
                                                <tr>
                                                    <td colspan="9" style="text-align:center; color:var(--text-muted);">Chưa có mã giảm giá nào</td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <c:forEach var="vc" items="${voucherList}">
                                                    <tr>
                                                        <td>${vc.voucherID}</td>
                                                        <td style="font-weight:700; letter-spacing:0.5px; color:var(--primary-color);">${vc.code}</td>
                                                        <td>
                                                            <input form="form_voucher_${vc.voucherID}" type="number" name="discountPct"
                                                                value="${vc.discountPct}" min="1" max="100" class="form-control"
                                                                style="padding:0.3rem; width:70px; border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td>
                                                            <span style="font-weight:600;">${vc.usedCount}</span>
                                                            <span style="color:var(--text-muted);">/ </span>
                                                            <input form="form_voucher_${vc.voucherID}" type="number" name="maxUsage"
                                                                value="${vc.maxUsage}" min="1" class="form-control"
                                                                style="padding:0.3rem; width:70px; border:1px solid var(--border-color); border-radius:4px; display:inline-block;">
                                                        </td>
                                                        <td>
                                                            <input form="form_voucher_${vc.voucherID}" type="date" name="expiryDate"
                                                                value="${vc.expiryDate}" class="form-control"
                                                                style="padding:0.3rem; border:1px solid var(--border-color); border-radius:4px;">
                                                        </td>
                                                        <td>
                                                            <c:choose>
                                                                <c:when test="${!vc.active}">
                                                                    <span style="background:rgba(156,163,175,0.15); color:#6b7280; padding:3px 8px; border-radius:20px; font-size:0.75rem; font-weight:600;">Tắt</span>
                                                                </c:when>
                                                                <c:when test="${vc.usedCount >= vc.maxUsage}">
                                                                    <span style="background:rgba(239,68,68,0.12); color:#dc2626; padding:3px 8px; border-radius:20px; font-size:0.75rem; font-weight:600;">Hết lượt</span>
                                                                </c:when>
                                                                <c:when test="${!vc.valid}">
                                                                    <span style="background:rgba(239,68,68,0.12); color:#dc2626; padding:3px 8px; border-radius:20px; font-size:0.75rem; font-weight:600;">Hết hạn</span>
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <span style="background:rgba(16,185,129,0.12); color:#059669; padding:3px 8px; border-radius:20px; font-size:0.75rem; font-weight:600;">Hoạt động</span>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </td>
                                                        <td style="text-align:center;">
                                                            <input form="form_voucher_${vc.voucherID}" type="checkbox" name="active"
                                                                ${vc.active ? 'checked' : ''}
                                                                style="width:18px; height:18px; cursor:pointer; accent-color:var(--success-color);">
                                                        </td>
                                                        <td style="font-size:0.82rem; color:var(--text-muted);">${vc.createdAt}</td>
                                                        <td style="display:flex; gap:0.5rem; align-items:center;">
                                                            <button form="form_voucher_${vc.voucherID}" type="submit"
                                                                class="btn btn-primary"
                                                                style="padding:0.3rem 0.6rem; font-size:0.8rem;">
                                                                <i class="fa-solid fa-save"></i> Save
                                                            </button>
                                                            <form action="AdminServlet" method="POST" style="margin:0;"
                                                                onsubmit="return confirm('Bạn có chắc chắn muốn xoá voucher này?');">
                                                                <input type="hidden" name="action" value="deleteVoucher">
                                                                <input type="hidden" name="voucherId" value="${vc.voucherID}">
                                                                <button type="submit" class="btn btn-danger"
                                                                    style="padding:0.3rem 0.6rem; font-size:0.8rem; background:var(--danger-color, #ef4444); color:white; border:none; border-radius:4px;">
                                                                    <i class="fa-solid fa-trash"></i> Del
                                                                </button>
                                                            </form>
                                                        </td>
                                                    </tr>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <script>
                            function generateVoucherCode() {
                                var chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
                                var code = '';
                                for (var i = 0; i < 8; i++) {
                                    code += chars.charAt(Math.floor(Math.random() * chars.length));
                                }
                                document.getElementById('voucherCodeInput').value = code;
                            }
                        </script>

                    </c:if>

                </main>
            </div>

            <script>
                /* ── Staged CSV Upload Logic ───────────────────────────────────────── */

                // Holds {file: File, stationId: int|null, stationName: str} for each queued file
                var csvQueue = [];

                // Build station <option> HTML from JSP-injected CSV_STATIONS array
                function csvStationOptions(selectedId) {
                    var opts = '<option value="">-- Chọn trạm --</option>';
                    (typeof CSV_STATIONS !== 'undefined' ? CSV_STATIONS : []).forEach(function (s) {
                        opts += '<option value="' + s.id + '"' +
                            (s.id === selectedId ? ' selected' : '') + '>' +
                            s.name + ' (' + s.region + ')</option>';
                    });
                    return opts;
                }

                // Handle new file selection (from picker or "add more" link)
                function csvHandlePick(fileList) {
                    var arr = Array.from(fileList);
                    arr.forEach(function (f) {
                        // Skip duplicates
                        var dup = csvQueue.some(function (q) { return q.file.name === f.name && q.file.size === f.size; });
                        if (!dup) csvQueue.push({ file: f, stationId: null, stationName: '' });
                    });
                    csvRenderTable();
                }

                // Render the preview table
                function csvRenderTable() {
                    var tbody = document.getElementById('csvFileTableBody');
                    var wrap = document.getElementById('csvPreviewWrap');
                    if (!tbody) return;

                    if (csvQueue.length === 0) {
                        wrap.style.display = 'none';
                        return;
                    }
                    wrap.style.display = '';

                    tbody.innerHTML = '';
                    csvQueue.forEach(function (item, idx) {
                        var tr = document.createElement('tr');
                        tr.style.borderBottom = '1px solid var(--border-color)';
                        tr.innerHTML =
                            '<td style="padding:0.45rem 0.35rem; max-width:160px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;" title="' + item.file.name + '">' +
                            '<i class="fa-solid fa-file-csv" style="color:var(--success-color)"></i> ' + item.file.name +
                            '</td>' +
                            '<td style="padding:0.3rem 0.35rem;">' +
                            '<select style="width:100%; padding:0.3rem 0.4rem; border-radius:6px; border:1px solid var(--border-color); background:var(--bg-white); color:var(--text-main); font-size:0.83rem;"' +
                            ' onchange="csvSetStation(' + idx + ', this.value, this.options[this.selectedIndex].text)">' +
                            csvStationOptions(item.stationId) +
                            '</select>' +
                            '</td>' +
                            '<td style="padding:0.3rem 0.2rem; text-align:center;">' +
                            '<button type="button" onclick="csvRemove(' + idx + ')" ' +
                            'style="background:none; border:none; cursor:pointer; color:#ef4444; font-size:1rem; line-height:1;" title="Xoá">' +
                            '<i class="fa-solid fa-xmark"></i></button>' +
                            '</td>';
                        tbody.appendChild(tr);
                    });

                    csvUpdateConfirmBtn();
                }

                function csvSetStation(idx, stationId, stationLabel) {
                    csvQueue[idx].stationId = stationId ? parseInt(stationId) : null;
                    csvQueue[idx].stationName = stationLabel || '';
                    csvUpdateConfirmBtn();
                }

                function csvRemove(idx) {
                    csvQueue.splice(idx, 1);
                    csvRenderTable();
                }

                // Enable confirm button only when all files have a station assigned
                function csvUpdateConfirmBtn() {
                    var btn = document.getElementById('csvConfirmBtn');
                    var hint = document.getElementById('csvHint');
                    if (!btn) return;
                    var allAssigned = csvQueue.length > 0 && csvQueue.every(function (q) { return q.stationId; });
                    btn.disabled = !allAssigned;
                    btn.style.opacity = allAssigned ? '1' : '0.45';
                    btn.style.cursor = allAssigned ? 'pointer' : 'not-allowed';
                    if (hint) hint.style.display = allAssigned ? 'none' : '';
                }

                // On form submit: inject files + stationId_N hidden inputs → submit
                function csvBuildSubmit(evt) {
                    if (csvQueue.length === 0) return false;

                    var form = document.getElementById('csvConfirmForm');
                    var hiddenWrap = document.getElementById('csvHiddenInputs');
                    hiddenWrap.innerHTML = '';

                    // Inject stationId_0, stationId_1 … and stationName_0, stationName_1 … params
                    csvQueue.forEach(function (item, idx) {
                        var inp = document.createElement('input');
                        inp.type = 'hidden';
                        inp.name = 'stationId_' + idx;
                        inp.value = item.stationId;
                        hiddenWrap.appendChild(inp);

                        var inp2 = document.createElement('input');
                        inp2.type = 'hidden';
                        inp2.name = 'stationName_' + idx;
                        inp2.value = item.stationName;
                        hiddenWrap.appendChild(inp2);
                    });

                    // Build a DataTransfer to attach real File objects to a file input
                    var dt = new DataTransfer();
                    csvQueue.forEach(function (item) { dt.items.add(item.file); });

                    // Remove old file input if exists, create new one
                    var existing = form.querySelector('input[type=file][name=csvFiles]');
                    if (existing) form.removeChild(existing);

                    var fileInput = document.createElement('input');
                    fileInput.type = 'file';
                    fileInput.name = 'csvFiles';
                    fileInput.multiple = true;
                    fileInput.style.display = 'none';
                    fileInput.files = dt.files;
                    form.appendChild(fileInput);

                    return true; // let form submit normally
                }
            </script>

        </body>

        </html>