<%@page contentType="text/html" pageEncoding="UTF-8" %>
    <%-- Auth guard: must be logged in Pro user (not Admin, not Free) --%>
        <% model.User fcUser=(model.User)(session !=null ? session.getAttribute("user") : null); if (fcUser==null) {
            response.sendRedirect("login.jsp"); return; } if ("Admin".equals(fcUser.getRole())) {
            response.sendRedirect("AdminServlet?action=dashboard"); return; } if (!"Pro".equals(fcUser.getTier())) {
            response.sendRedirect("DashboardServlet?upgradeRequired=true"); return; } %>
            <%@ taglib uri="jakarta.tags.core" prefix="c" %>
                <!DOCTYPE html>
                <html lang="en">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>AI Forecast - Rainfall Analytics</title>
                    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"
                        rel="stylesheet">
                    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap"
                        rel="stylesheet">
                    <link rel="stylesheet" href="css/style.css">
                    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

                    <style>
                        /* ── Forecast Result Cards ── */
                        .forecast-result-grid {
                            display: grid;
                            grid-template-columns: repeat(3, 1fr);
                            gap: 1.25rem;
                            margin-bottom: 1.5rem;
                        }

                        .fc-card {
                            background: var(--bg-white);
                            border-radius: 14px;
                            padding: 1.75rem 1.5rem;
                            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.07);
                            display: flex;
                            flex-direction: column;
                            align-items: center;
                            text-align: center;
                            position: relative;
                            overflow: hidden;
                            animation: fadeSlideUp 0.5s ease both;
                        }

                        .fc-card:nth-child(2) {
                            animation-delay: 0.1s;
                        }

                        .fc-card:nth-child(3) {
                            animation-delay: 0.2s;
                        }

                        @keyframes fadeSlideUp {
                            from {
                                opacity: 0;
                                transform: translateY(20px);
                            }

                            to {
                                opacity: 1;
                                transform: translateY(0);
                            }
                        }

                        .fc-card::before {
                            content: '';
                            position: absolute;
                            top: 0;
                            left: 0;
                            right: 0;
                            height: 4px;
                        }

                        .fc-card.card-month::before {
                            background: linear-gradient(90deg, #3b82f6, #60a5fa);
                        }

                        .fc-card.card-rain::before {
                            background: linear-gradient(90deg, #0284c7, #38bdf8);
                        }

                        .fc-card.card-risk-danger::before {
                            background: linear-gradient(90deg, #ef4444, #f87171);
                        }

                        .fc-card.card-risk-warning::before {
                            background: linear-gradient(90deg, #f59e0b, #fbbf24);
                        }

                        .fc-card.card-risk-normal::before {
                            background: linear-gradient(90deg, #10b981, #34d399);
                        }

                        .fc-icon {
                            width: 56px;
                            height: 56px;
                            border-radius: 50%;
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            font-size: 1.4rem;
                            margin-bottom: 1rem;
                        }

                        .icon-blue {
                            background: rgba(59, 130, 246, 0.12);
                            color: #3b82f6;
                        }

                        .icon-cyan {
                            background: rgba(2, 132, 199, 0.12);
                            color: #0284c7;
                        }

                        .icon-red {
                            background: rgba(239, 68, 68, 0.12);
                            color: #ef4444;
                        }

                        .icon-amber {
                            background: rgba(245, 158, 11, 0.12);
                            color: #f59e0b;
                        }

                        .icon-green {
                            background: rgba(16, 185, 129, 0.12);
                            color: #10b981;
                        }

                        .fc-label {
                            font-size: 0.78rem;
                            font-weight: 600;
                            text-transform: uppercase;
                            letter-spacing: 0.07em;
                            color: var(--text-muted);
                            margin-bottom: 0.5rem;
                        }

                        .fc-value {
                            font-size: 2.2rem;
                            font-weight: 700;
                            color: var(--text-primary);
                            line-height: 1.1;
                        }

                        .fc-unit {
                            font-size: 0.95rem;
                            color: var(--text-muted);
                            margin-left: 4px;
                        }

                        .fc-sub {
                            font-size: 0.82rem;
                            color: var(--text-muted);
                            margin-top: 0.5rem;
                        }

                        /* Risk badge inside card */
                        .risk-pill {
                            display: inline-flex;
                            align-items: center;
                            gap: 0.4rem;
                            padding: 0.45rem 1.1rem;
                            border-radius: 999px;
                            font-size: 0.9rem;
                            font-weight: 600;
                            margin-top: 0.6rem;
                        }

                        .risk-pill-danger {
                            background: rgba(239, 68, 68, 0.12);
                            color: #dc2626;
                        }

                        .risk-pill-warning {
                            background: rgba(245, 158, 11, 0.12);
                            color: #b45309;
                        }

                        .risk-pill-normal {
                            background: rgba(16, 185, 129, 0.12);
                            color: #059669;
                        }

                        /* ── Advice Banner ── */
                        .advice-banner {
                            border-radius: 14px;
                            padding: 1.25rem 1.5rem;
                            margin-bottom: 1.5rem;
                            display: flex;
                            align-items: flex-start;
                            gap: 1rem;
                            animation: fadeSlideUp 0.5s 0.3s ease both;
                        }

                        .advice-banner.danger {
                            background: rgba(239, 68, 68, 0.08);
                            border-left: 4px solid #ef4444;
                        }

                        .advice-banner.warning {
                            background: rgba(245, 158, 11, 0.09);
                            border-left: 4px solid #f59e0b;
                        }

                        .advice-banner.normal {
                            background: rgba(16, 185, 129, 0.08);
                            border-left: 4px solid #10b981;
                        }

                        .advice-icon {
                            font-size: 1.6rem;
                            margin-top: 2px;
                            flex-shrink: 0;
                        }

                        .advice-title {
                            font-weight: 700;
                            font-size: 1rem;
                            margin-bottom: 4px;
                        }

                        .advice-text {
                            font-size: 0.9rem;
                            color: var(--text-muted);
                            line-height: 1.6;
                        }

                        /* ── Chart Card ── */
                        .chart-card {
                            background: var(--bg-white);
                            border-radius: 14px;
                            padding: 1.5rem;
                            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.07);
                            margin-bottom: 1.5rem;
                            animation: fadeSlideUp 0.5s 0.35s ease both;
                        }

                        .chart-card canvas {
                            max-height: 280px;
                        }

                        /* ── Forecast Form Card ── */
                        .form-card {
                            background: var(--bg-white);
                            border-radius: 14px;
                            padding: 1.5rem;
                            box-shadow: 0 2px 12px rgba(0, 0, 0, 0.07);
                            margin-bottom: 1.5rem;
                        }

                        @media (max-width: 768px) {
                            .forecast-result-grid {
                                grid-template-columns: 1fr;
                            }
                        }

                        /* Loading Overlay */
                        .loading-overlay {
                            position: fixed;
                            top: 0;
                            left: 0;
                            right: 0;
                            bottom: 0;
                            background: var(--bg-glass-light);
                            backdrop-filter: var(--blur-md);
                            -webkit-backdrop-filter: var(--blur-md);
                            z-index: 9999;
                            display: flex;
                            flex-direction: column;
                            align-items: center;
                            justify-content: center;
                            opacity: 0;
                            visibility: hidden;
                            transition: opacity 0.3s ease;
                        }

                        .loading-overlay.active {
                            opacity: 1;
                            visibility: visible;
                        }

                        .spinner {
                            width: 50px;
                            height: 50px;
                            border: 4px solid rgba(11, 108, 179, 0.2);
                            border-top-color: var(--primary-color);
                            border-radius: 50%;
                            animation: spin 1s linear infinite;
                            margin-bottom: 1rem;
                        }

                        @keyframes spin {
                            to {
                                transform: rotate(360deg);
                            }
                        }

                        /* ── Comparison / Upload Feature ── */
                        .comparison-section {
                            margin-top: 0.5rem;
                        }

                        .upload-zone {
                            border: 2px dashed rgba(11, 108, 179, 0.35);
                            border-radius: 12px;
                            padding: 2rem 1.5rem;
                            text-align: center;
                            cursor: pointer;
                            transition: border-color 0.25s, background 0.25s;
                            background: rgba(11, 108, 179, 0.03);
                            position: relative;
                        }

                        .upload-zone:hover, .upload-zone.drag-over {
                            border-color: var(--primary-color);
                            background: rgba(11, 108, 179, 0.07);
                        }

                        .upload-zone input[type="file"] {
                            position: absolute;
                            inset: 0;
                            opacity: 0;
                            cursor: pointer;
                            width: 100%;
                            height: 100%;
                        }

                        .upload-icon {
                            font-size: 2.4rem;
                            color: var(--primary-color);
                            margin-bottom: 0.75rem;
                        }

                        .upload-hint {
                            font-size: 0.82rem;
                            color: var(--text-muted);
                            margin-top: 0.5rem;
                        }

                        .upload-filename {
                            font-size: 0.9rem;
                            font-weight: 600;
                            color: var(--primary-color);
                            margin-top: 0.6rem;
                        }

                        .metrics-grid {
                            display: grid;
                            grid-template-columns: repeat(4, 1fr);
                            gap: 1rem;
                            margin-bottom: 1.5rem;
                        }

                        @media (max-width: 900px) {
                            .metrics-grid { grid-template-columns: repeat(2, 1fr); }
                        }

                        @media (max-width: 500px) {
                            .metrics-grid { grid-template-columns: 1fr; }
                        }

                        .metric-box {
                            background: var(--bg-white);
                            border-radius: 12px;
                            padding: 1.2rem 1rem;
                            text-align: center;
                            box-shadow: 0 2px 10px rgba(0,0,0,0.06);
                            animation: fadeSlideUp 0.4s ease both;
                            border-top: 4px solid transparent;
                        }

                        .metric-box.blue  { border-top-color: #3b82f6; }
                        .metric-box.amber { border-top-color: #f59e0b; }
                        .metric-box.green { border-top-color: #10b981; }
                        .metric-box.purple{ border-top-color: #8b5cf6; }

                        .metric-label {
                            font-size: 0.73rem;
                            font-weight: 600;
                            text-transform: uppercase;
                            letter-spacing: 0.07em;
                            color: var(--text-muted);
                            margin-bottom: 0.5rem;
                        }

                        .metric-value {
                            font-size: 1.9rem;
                            font-weight: 700;
                            color: var(--text-primary);
                            line-height: 1.1;
                        }

                        .metric-sub {
                            font-size: 0.78rem;
                            color: var(--text-muted);
                            margin-top: 0.3rem;
                        }

                        .accuracy-badge {
                            display: inline-flex;
                            align-items: center;
                            gap: 0.5rem;
                            padding: 0.4rem 1.2rem;
                            border-radius: 999px;
                            font-size: 1rem;
                            font-weight: 700;
                            margin-top: 0.5rem;
                        }

                        .badge-excellent { background: rgba(16,185,129,0.15); color: #059669; }
                        .badge-good      { background: rgba(59,130,246,0.13); color: #2563eb; }
                        .badge-fair      { background: rgba(245,158,11,0.13); color: #b45309; }
                        .badge-poor      { background: rgba(239,68,68,0.13);  color: #dc2626; }

                        .comparison-chart-card {
                            background: var(--bg-white);
                            border-radius: 14px;
                            padding: 1.5rem;
                            box-shadow: 0 2px 12px rgba(0,0,0,0.07);
                            margin-bottom: 1.5rem;
                            animation: fadeSlideUp 0.4s ease both;
                        }

                        .comparison-chart-card canvas {
                            max-height: 300px;
                        }

                        .upload-error {
                            background: rgba(239,68,68,0.09);
                            border-left: 4px solid #ef4444;
                            border-radius: 8px;
                            padding: 0.75rem 1rem;
                            color: #dc2626;
                            font-size: 0.88rem;
                            margin-top: 0.75rem;
                            display: none;
                        }

                        .section-divider {
                            display: flex;
                            align-items: center;
                            gap: 0.75rem;
                            margin: 1.75rem 0 1.25rem;
                            color: var(--text-muted);
                            font-size: 0.82rem;
                            font-weight: 600;
                            text-transform: uppercase;
                            letter-spacing: 0.08em;
                        }

                        .section-divider::before,
                        .section-divider::after {
                            content: '';
                            flex: 1;
                            height: 1px;
                            background: rgba(0,0,0,0.08);
                        }
                    </style>
                </head>

                <body>

                    <div class="dashboard-container">
                        <!-- Sidebar -->
                        <aside class="sidebar">
                            <div class="sidebar-header">
                                <a href="index.jsp" class="logo">
                                    <i class="fa-solid fa-cloud-rain"></i> Rainfall Analytics
                                </a>
                            </div>
                            <ul class="sidebar-menu">
                                <li><a href="DashboardServlet"><i class="fa-solid fa-chart-pie"></i> Dashboard</a></li>
                                <li><a href="DashboardServlet?stations=true"><i class="fa-solid fa-broadcast-tower"></i> Stations</a></li>
                                <li><a href="DashboardServlet?history=true"><i
                                            class="fa-solid fa-clock-rotate-left"></i>
                                        Historical Data</a></li>
                                 <li><a href="compare"><i class="fa-solid fa-code-compare"></i> Compare Stations</a></li>
                                 <li><a href="alerts"><i class="fa-solid fa-bell"></i> Alert Rules</a></li>
                                 <li><a href="cart"><i class="fa-solid fa-cart-shopping"></i> Report Cart</a></li>
                                <c:choose>
                                    <c:when
                                        test="${sessionScope.user.tier == 'Pro' || sessionScope.user.role == 'Admin'}">
                                        <li><a href="ForecastServlet" class="active"><i
                                                    class="fa-solid fa-wand-magic-sparkles"></i> AI Forecast</a></li>
                                        <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot</a></li>
                                    </c:when>
                                    <c:otherwise>
                                        <li><a href="#" onclick="openUpgradeModal(); return false;"
                                                style="opacity:0.55;" title="Pro feature"><i class="fa-solid fa-lock"
                                                    style="font-size:0.8em;"></i> AI
                                                Forecast</a></li>
                                        <li><a href="#" onclick="openUpgradeModal(); return false;"
                                                style="opacity:0.55;" title="Pro feature"><i class="fa-solid fa-lock"
                                                    style="font-size:0.8em;"></i> AI
                                                Chatbot</a></li>
                                    </c:otherwise>
                                </c:choose>
                                <c:if test="${sessionScope.user.tier == 'Free'}">
                                    <li><a href="#" onclick="openUpgradeModal(); return false;" class="text-warning">
                                            <i class="fa-solid fa-crown"></i> Upgrade to Pro</a></li>
                                </c:if>
                                <li><a href="UserFeedbackServlet?action=list"><i class="fa-solid fa-comment-dots"></i> Feedback</a></li>
                                <li><a href="profile.jsp"><i class="fa-solid fa-user"></i> Profile</a></li>
                                <li><a href="AuthServlet?action=logout"><i
                                            class="fa-solid fa-arrow-right-from-bracket"></i>
                                        Logout</a></li>
                            </ul>
                        </aside>

                        <!-- Main Content -->
                        <main class="main-content">
                            <header class="page-header">
                                <div>
                                    <h1>AI Monthly Rainfall Forecast</h1>
                                    <p class="text-muted">Powered by Prophet Time-Series Analysis</p>
                                </div>
                                <div class="user-profile">
                                    <span class="badge badge-pro">PRO PLAN</span>
                                    <div class="avatar">
                                        <c:choose>
                                            <c:when test="${not empty sessionScope.user.profileImage}">
                                                <img src="${sessionScope.user.profileImage}" alt=""
                                                    style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                                                    onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                                                <span style="display:none;">${sessionScope.user.username.substring(0,
                                                    1).toUpperCase()}</span>
                                            </c:when>
                                            <c:otherwise>
                                                ${sessionScope.user.username.substring(0, 1).toUpperCase()}
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </header>

                            <!-- Forecast Controls -->
                            <div class="form-card">
                                <form id="forecastForm" action="ForecastServlet" method="POST"
                                    class="d-flex align-center gap-2">
                                    <input type="hidden" name="action" value="execute_forecast">
                                    <div style="flex: 1;">
                                        <label class="form-label" for="region">Select Region</label>
                                        <select class="form-control" name="region" id="region" required>
                                            <option value="Hà Nội" ${selectedRegion=='Hà Nội' ? 'selected' : '' }>Hà Nội
                                                (North)
                                            </option>
                                            <option value="Đà Nẵng" ${selectedRegion=='Đà Nẵng' ? 'selected' : '' }>Đà
                                                Nẵng
                                                (Central)</option>
                                            <option value="TP. Hồ Chí Minh" ${selectedRegion=='TP. Hồ Chí Minh'
                                                ? 'selected' : '' }>TP. Hồ Chí Minh (South)</option>
                                        </select>
                                    </div>
                                    <div style="flex: 1;">
                                        <label class="form-label" for="target_month">Select Month</label>
                                        <input type="month" class="form-control" name="target_month" id="target_month"
                                            value="${selectedMonth}" min="2010-01" max="2030-12" required>
                                    </div>
                                    <div style="margin-top: 28px;">
                                        <button type="submit" class="btn btn-primary"><i class="fa-solid fa-bolt"></i>
                                            Generate
                                            Forecast</button>
                                    </div>
                                </form>
                            </div>

                            <!-- Loading Overlay -->
                            <div class="loading-overlay" id="loadingOverlay">
                                <div class="spinner"></div>
                                <h3 style="color: var(--primary-color); margin-bottom: 0.5rem;">Analyzing Data...</h3>
                                <p class="text-muted">Prophet AI is generating your forecast</p>
                            </div>

                            <c:if test="${not empty forecast}">

                                <%-- Determine advice and CSS class based on risk level --%>
                                    <c:set var="adviceClass" value="normal" />
                                    <c:set var="adviceTitle" value="☀️ Thời tiết thuận lợi" />
                                    <c:set var="adviceText"
                                        value="Lượng mưa trong mức bình thường. Thời tiết khá thuận lợi cho các hoạt động ngoài trời. Không cần chuẩn bị đặc biệt." />
                                    <c:set var="riskIconClass" value="icon-green" />
                                    <c:set var="riskPillClass" value="risk-pill-normal" />
                                    <c:set var="riskIcon" value="fa-sun" />
                                    <c:set var="cardRiskClass" value="card-risk-normal" />

                                    <c:if test="${forecast.riskLevel == 'Mưa lớn'}">
                                        <c:set var="adviceClass" value="warning" />
                                        <c:set var="adviceTitle" value="🌧️ Cảnh báo mưa lớn" />
                                        <c:set var="adviceText"
                                            value="Lượng mưa dự báo vượt ngưỡng 120mm. Nên mang theo áo mưa và ô khi ra ngoài. Chú ý an toàn giao thông khi trời mưa lớn và tránh các vùng trũng thấp." />
                                        <c:set var="riskIconClass" value="icon-amber" />
                                        <c:set var="riskPillClass" value="risk-pill-warning" />
                                        <c:set var="riskIcon" value="fa-cloud-showers-heavy" />
                                        <c:set var="cardRiskClass" value="card-risk-warning" />
                                    </c:if>

                                    <c:if test="${forecast.riskLevel == 'Nguy cơ ngập'}">
                                        <c:set var="adviceClass" value="danger" />
                                        <c:set var="adviceTitle" value="🚨 Nguy cơ ngập lụt cao" />
                                        <c:set var="adviceText"
                                            value="Lượng mưa dự báo vượt 200mm — ngưỡng nguy hiểm. Hạn chế di chuyển khi trời mưa to. Tránh xa các vùng trũng, khu vực thường xuyên ngập. Theo dõi cảnh báo của cơ quan khí tượng địa phương." />
                                        <c:set var="riskIconClass" value="icon-red" />
                                        <c:set var="riskPillClass" value="risk-pill-danger" />
                                        <c:set var="riskIcon" value="fa-triangle-exclamation" />
                                        <c:set var="cardRiskClass" value="card-risk-danger" />
                                    </c:if>

                                    <!-- Result Cards -->
                                    <div class="forecast-result-grid">

                                        <!-- Card 1: Month -->
                                        <div class="fc-card card-month"
                                            style="animation: fadeSlideUp 0.5s ease both, pulse-ring 4s infinite;">
                                            <div class="fc-icon icon-blue">
                                                <i class="fa-solid fa-calendar-days"></i>
                                            </div>
                                            <div class="fc-label">Tháng Dự Báo</div>
                                            <div class="fc-value">${forecast.forecastMonth}</div>
                                            <div class="fc-sub">
                                                <i class="fa-solid fa-location-dot"></i> ${selectedRegion}
                                            </div>
                                        </div>

                                        <!-- Card 2: Rainfall -->
                                        <div class="fc-card card-rain">
                                            <div class="fc-icon icon-cyan">
                                                <i class="fa-solid fa-droplet"></i>
                                            </div>
                                            <div class="fc-label">Lượng Mưa Dự Báo</div>
                                            <div class="fc-value">
                                                ${forecast.predictedRainfall}
                                                <span class="fc-unit">mm</span>
                                            </div>
                                            <div class="fc-sub">Dựa trên mô hình Prophet AI</div>
                                        </div>

                                        <!-- Card 3: Risk -->
                                        <div class="fc-card ${cardRiskClass}">
                                            <div class="fc-icon ${riskIconClass}">
                                                <i class="fa-solid ${riskIcon}"></i>
                                            </div>
                                            <div class="fc-label">Mức Độ Rủi Ro</div>
                                            <div class="risk-pill ${riskPillClass}">
                                                <i class="fa-solid ${riskIcon}"></i>
                                                ${forecast.riskLevel}
                                            </div>
                                            <div class="fc-sub">Phân loại theo ngưỡng mm/tháng</div>
                                        </div>
                                    </div>

                                    <!-- Advice Banner -->
                                    <div class="advice-banner ${adviceClass}">
                                        <div class="advice-icon">
                                            <c:choose>
                                                <c:when test="${forecast.riskLevel == 'Nguy cơ ngập'}">🚨</c:when>
                                                <c:when test="${forecast.riskLevel == 'Mưa lớn'}">🌧️</c:when>
                                                <c:otherwise>☀️</c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div>
                                            <div class="advice-title">${adviceTitle}</div>
                                            <div class="advice-text">${adviceText}</div>
                                        </div>
                                    </div>

                                    <!-- Prophet Forecast Chart -->
                                    <div class="chart-card">
                                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom:1rem; flex-wrap: wrap; gap: 1rem;">
                                            <h3 class="card-title" style="margin-bottom:0;">
                                                <i class="fa-solid fa-chart-line" style="color:var(--primary-color)"></i>
                                                Biểu đồ lượng mưa — ${selectedRegion}
                                            </h3>
                                            <div>
                                                <button onclick="document.getElementById('chartActualInput').click()" class="btn" style="background: rgba(11,108,179,0.1); color: #0b6cb3; border: none; padding: 0.4rem 0.8rem; border-radius: 6px; font-size: 0.85rem; font-weight: 600; display: inline-flex; align-items: center; gap: 0.4rem; cursor: pointer; transition: background 0.2s;" onmouseover="this.style.background='rgba(11,108,179,0.2)'" onmouseout="this.style.background='rgba(11,108,179,0.1)'" title="Tải dữ liệu đối chiếu (.csv)">
                                                    <i class="fa-solid fa-upload"></i> Kiểm chứng độ chính xác
                                                </button>
                                                <input type="file" id="chartActualInput" accept=".csv" style="display: none;" onchange="handleChartUpload(this)">
                                            </div>
                                        </div>
                                        
                                        <div id="chartMaeBadge" style="display:none; margin-bottom: 1rem; padding: 0.5rem 0.8rem; background: rgba(16,185,129,0.1); color: #059669; border-radius: 6px; font-size: 0.85rem; font-weight: 600; width: fit-content; align-items: center; gap: 0.5rem;">
                                            <i class="fa-solid fa-circle-check"></i> Sai số trung bình (MAE): <span id="chartMaeValue">--</span> mm/tháng
                                            <span id="chartMaeCount" style="font-weight: 400; opacity: 0.8; font-size: 0.75rem;"></span>
                                        </div>
                                        
                                        <div id="chartUploadError" style="display:none; margin-bottom: 1rem; padding: 0.5rem 0.8rem; background: rgba(239,68,68,0.1); color: #dc2626; border-radius: 6px; font-size: 0.85rem; width: fit-content;">
                                        </div>

                                        <canvas id="prophetChart"></canvas>
                                        <p class="text-muted"
                                            style="font-size:0.82rem; font-style:italic; margin-top:1rem; text-align:center;">
                                            <i class="fa-solid fa-circle-info"></i>
                                            Kết quả được tạo bởi mô hình Prophet dựa trên dữ liệu lịch sử. Chỉ mang tính
                                            chất tham khảo.
                                        </p>
                                    </div>

                                    <script>
                                        var prophetChartInst = null;
                                        var prophetLabelsGlobal = [];
                                        var prophetDataGlobal = [];
                                        
                                        (function () {
                                            function labelFor(str) {
                                                var parts = str.split('-');
                                                var names = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                                                return names[parseInt(parts[1]) - 1] + ' ' + parts[0];
                                            }

                                            // The JSON array provided by the servlet is injected directly
                                            var forecastsList = ${empty forecastsJson ? '[]' : forecastsJson};

                                            var labels = [], data = [], pointColors = [];
                                            var rawMonths = [];
                                            var targetMonth = '${forecast.forecastMonth}';

                                            if (forecastsList.length > 0) {
                                                for (var i = 0; i < forecastsList.length; i++) {
                                                    var fc = forecastsList[i];
                                                    rawMonths.push(fc.month);
                                                    labels.push(labelFor(fc.month));
                                                    data.push(fc.predicted_rain_mm);
                                                    
                                                    // Historical vs Predicted styling. 
                                                    // If explanation says "Dự báo quá khứ", it's past data.
                                                    var explNote = (fc.explanation && fc.explanation.note) ? fc.explanation.note : "";
                                                    var isHistorical = explNote.indexOf("Dự báo quá khứ") !== -1;
                                                    
                                                    if (fc.month === targetMonth) {
                                                        pointColors.push('#ef4444'); // Target month is Red
                                                    } else if (isHistorical) {
                                                        pointColors.push('#f97316'); // Historical data is Orange-ish
                                                    } else {
                                                        pointColors.push('rgba(11,108,179,0.8)'); // Future forecast is Blue
                                                    }
                                                }
                                            } else {
                                                // Fallback if empty (e.g if DB fetch failed)
                                                var baseStr = targetMonth; // "YYYY-MM"
                                                if (!baseStr) {
                                                    var d = new Date();
                                                    baseStr = d.getFullYear() + '-' + ((d.getMonth() + 2) < 10 ? '0' : '') + (d.getMonth() + 2);
                                                }
                                                var parts = baseStr.split('-');
                                                var year = parseInt(parts[0]);
                                                var month = parseInt(parts[1]);

                                                function addMonths(y, m, delta) {
                                                    var d = new Date(y, m - 1 + delta, 1);
                                                    var ly = d.getFullYear();
                                                    var lm = d.getMonth() + 1;
                                                    return ly + '-' + (lm < 10 ? '0' + lm : lm);
                                                }

                                                var centerRain = parseFloat('${forecast.predictedRainfall}' || '0');
                                                var offsets = [-0.35, -0.15, 0.10, 0.25, 0.05, 0, 0.08, 0.20, -0.05, -0.20, -0.30, -0.10];
                                                
                                                for (var i = -5; i <= 6; i++) {
                                                    var mStr = addMonths(year, month, i);
                                                    rawMonths.push(mStr);
                                                    labels.push(labelFor(mStr));
                                                    var v = Math.max(0, centerRain + centerRain * offsets[i + 5]);
                                                    data.push(parseFloat(v.toFixed(1)));
                                                    pointColors.push(i === 0 ? '#ef4444' : 'rgba(11,108,179,0.8)');
                                                }
                                            }
                                            
                                            prophetLabelsGlobal = rawMonths;
                                            prophetDataGlobal = data;

                                            var ctx = document.getElementById('prophetChart').getContext('2d');
                                            prophetChartInst = new Chart(ctx, {
                                                type: 'line',
                                                data: {
                                                    labels: labels,
                                                    datasets: [{
                                                        label: 'Lượng mưa dự báo (mm)',
                                                        data: data,
                                                        borderColor: '#0b6cb3',
                                                        backgroundColor: 'transparent',
                                                        pointBackgroundColor: pointColors,
                                                        pointRadius: function (ctx2) {
                                                            return ctx2.dataIndex === 5 ? 8 : 4;
                                                        },
                                                        pointHoverRadius: 8,
                                                        tension: 0.4,
                                                        borderWidth: 2.5,
                                                        fill: false // Removed the area fill
                                                    },
                                                    {
                                                        label: 'Lượng mưa thực tế (mm)',
                                                        data: Array(12).fill(null),
                                                        borderColor: '#ef4444',
                                                        backgroundColor: 'transparent',
                                                        pointBackgroundColor: '#ef4444',
                                                        pointRadius: 4,
                                                        pointHoverRadius: 6,
                                                        tension: 0.4,
                                                        borderWidth: 2.5,
                                                        fill: false,
                                                        hidden: true
                                                    }]
                                                },
                                                options: {
                                                    responsive: true,
                                                    interaction: { intersect: false, mode: 'index' },
                                                    plugins: {
                                                        legend: { 
                                                            display: false,
                                                            labels: {
                                                                usePointStyle: true,
                                                                filter: function(item, chart) {
                                                                    return chart.datasets[item.datasetIndex].hidden === false;
                                                                }
                                                            }
                                                        },
                                                        tooltip: {
                                                            callbacks: {
                                                                label: function (ctx2) {
                                                                    if (ctx2.parsed.y === null) return ctx2.dataset.label + ': N/A';
                                                                    return ' ' + ctx2.parsed.y.toFixed(1) + ' mm';
                                                                },
                                                                title: function (items) {
                                                                    var t = items[0].label;
                                                                    if (items[0].datasetIndex === 0 && items[0].dataIndex === 5) t += ' ⭐ Tháng dự báo';
                                                                    return t;
                                                                }
                                                            }
                                                        }
                                                    },
                                                    scales: {
                                                        y: {
                                                            beginAtZero: true,
                                                            title: { display: true, text: 'mm' },
                                                            grid: { color: 'rgba(0,0,0,0.05)' }
                                                        },
                                                        x: {
                                                            grid: { display: false }
                                                        }
                                                    }
                                                }
                                            });
                                        })();
                                        
                                        function handleChartUpload(input) {
                                            var file = input.files[0];
                                            if (!file) return;
                                            
                                            var errDiv = document.getElementById('chartUploadError');
                                            var badgeDiv = document.getElementById('chartMaeBadge');
                                            errDiv.style.display = 'none';
                                            
                                            if (!file.name.toLowerCase().endsWith('.csv')) {
                                                errDiv.textContent = 'Vui lòng chọn file định dạng .csv';
                                                errDiv.style.display = 'block';
                                                input.value = '';
                                                return;
                                            }
                                            
                                            var reader = new FileReader();
                                            reader.onload = function(e) {
                                                var text = e.target.result;
                                                var lines = text.trim().split(/\r?\n/);
                                                var monthlySums = {}; 
                                                
                                                var header = [];
                                                for (var i = 0; i < lines.length; i++) {
                                                    var cols = lines[i].split(',').map(function(c){ return c.trim().replace(/^"|"/g,''); });
                                                    if (i === 0) {
                                                        header = cols.map(function(c){ return c.toLowerCase(); });
                                                        continue;
                                                    }
                                                    if (cols.length < 2) continue;
                                                    
                                                    var dateIdx = header.indexOf('date') > -1 ? header.indexOf('date') : header.indexOf('timestamp');
                                                    var rainIdx = -1;
                                                    ['actual_rainfall', 'rainfall', 'prcp', 'y', 'rainfall_mm'].forEach(function(col) {
                                                        if (rainIdx < 0 && header.indexOf(col) > -1) rainIdx = header.indexOf(col);
                                                    });
                                                    if (dateIdx < 0) dateIdx = 0;
                                                    if (rainIdx < 0) rainIdx = 1;
                                                    
                                                    var dateVal = cols[dateIdx] || '';
                                                    var rainVal = parseFloat(cols[rainIdx]);
                                                    if (!dateVal || isNaN(rainVal)) continue;
                                                    
                                                    var m = dateVal.match(/(\d{4})[\-\/](\d{1,2})/);
                                                    if (m) {
                                                        var mo = m[2].length === 1 ? '0' + m[2] : m[2];
                                                        var mKey = m[1] + '-' + mo;
                                                        if (!monthlySums[mKey]) monthlySums[mKey] = 0;
                                                        monthlySums[mKey] += rainVal;
                                                    }
                                                }
                                                
                                                var actualData = [];
                                                var totalError = 0;
                                                var count = 0;
                                                
                                                for (var j = 0; j < prophetLabelsGlobal.length; j++) {
                                                    var mKey = prophetLabelsGlobal[j];
                                                    if (monthlySums[mKey] !== undefined) {
                                                        actualData.push(monthlySums[mKey]);
                                                        totalError += Math.abs(monthlySums[mKey] - prophetDataGlobal[j]);
                                                        count++;
                                                    } else {
                                                        actualData.push(null);
                                                    }
                                                }
                                                
                                                if (count === 0) {
                                                    errDiv.textContent = 'Không có dữ liệu tháng nào khớp với khoảng thời gian của biểu đồ.';
                                                    errDiv.style.display = 'block';
                                                    return;
                                                }
                                                
                                                var mae = totalError / count;
                                                document.getElementById('chartMaeValue').textContent = mae.toFixed(1);
                                                document.getElementById('chartMaeCount').textContent = '(từ ' + count + ' tháng)';
                                                badgeDiv.style.display = 'flex';
                                                
                                                // Make AI line dashed
                                                prophetChartInst.data.datasets[0].borderDash = [5, 5];
                                                
                                                // Update actual line
                                                prophetChartInst.data.datasets[1].data = actualData;
                                                prophetChartInst.data.datasets[1].hidden = false;
                                                
                                                // Show legend
                                                prophetChartInst.options.plugins.legend.display = true;
                                                prophetChartInst.update();
                                            };
                                            reader.readAsText(file);
                                        }
                                    </script>

                                    <!-- ═══════════════════════════════════════════ -->
                                    <!-- SECTION: Upload Dữ liệu Thực tế & So sánh -->
                                    <!-- ═══════════════════════════════════════════ -->
                                    <div class="comparison-section" id="comparisonSection">

                                        <div class="section-divider">
                                            <i class="fa-solid fa-upload"></i>
                                            Xác minh độ chính xác với dữ liệu thực tế
                                        </div>

                                        <!-- Upload Card -->
                                        <div class="form-card">
                                            <h3 class="card-title" style="margin-bottom:0.3rem;">
                                                <i class="fa-solid fa-file-csv" style="color:var(--primary-color)"></i>
                                                Tải lên dữ liệu thực tế
                                            </h3>
                                            <p class="text-muted" style="font-size:0.85rem; margin-bottom:1.1rem;">
                                                Upload file CSV chứa dữ liệu lượng mưa được đo thực tế để so sánh với kết quả AI.
                                            </p>

                                            <!-- Format guide -->
                                            <div style="background:rgba(11,108,179,0.06); border-radius:10px; padding:0.85rem 1.1rem; margin-bottom:1.25rem; font-size:0.83rem;">
                                                <strong><i class="fa-solid fa-circle-info" style="color:var(--primary-color)"></i> Định dạng CSV yêu cầu:</strong>
                                                <div style="margin-top:0.5rem; font-family:monospace; background:#f8fafc; border-radius:6px; padding:0.6rem 0.9rem; border:1px solid rgba(0,0,0,0.08);">
                                                    date,actual_rainfall<br>
                                                    2025-05,142.5<br>
                                                    <span style="color:#94a3b8;">2025-06,98.0 &lt;-- thêm nhiều tháng nếu muốn</span>
                                                </div>
                                            </div>

                                            <!-- Drop zone -->
                                            <div class="upload-zone" id="uploadZone">
                                                <input type="file" id="actualDataFile" accept=".csv">
                                                <div class="upload-icon"><i class="fa-solid fa-cloud-arrow-up"></i></div>
                                                <div style="font-weight:600; color:var(--text-primary); margin-bottom:0.3rem;">Kéo thả hoặc nhấp để chọn file CSV</div>
                                                <div class="upload-hint">Chỉ hỗ trợ định dạng .csv</div>
                                                <div class="upload-filename" id="selectedFileName" style="display:none;"></div>
                                            </div>

                                            <div class="upload-error" id="uploadError"></div>

                                            <div style="margin-top:1.1rem; display:flex; gap:0.75rem; align-items:center;">
                                                <button id="analyzeBtn" class="btn btn-primary" disabled onclick="runComparison()">
                                                    <i class="fa-solid fa-chart-column"></i> Phân tích So sánh
                                                </button>
                                                <button id="clearCompBtn" class="btn" style="display:none; background:rgba(0,0,0,0.06); color:var(--text-primary);" onclick="clearComparison()">
                                                    <i class="fa-solid fa-xmark"></i> Xoá kết quả
                                                </button>
                                            </div>
                                        </div>

                                        <!-- Comparison Results (hidden until CSV loaded) -->
                                        <div id="comparisonResults" style="display:none;">

                                            <!-- Metric boxes -->
                                            <div class="metrics-grid" id="metricsGrid"></div>

                                            <!-- Comparison Chart -->
                                            <div class="comparison-chart-card">
                                                <h3 class="card-title" style="margin-bottom:1rem;">
                                                    <i class="fa-solid fa-chart-line" style="color:#f97316"></i>
                                                    Biểu đồ So sánh: Dự báo AI vs Thực tế
                                                </h3>
                                                <canvas id="comparisonChart"></canvas>
                                                <p class="text-muted" style="font-size:0.8rem; margin-top:1rem; text-align:center; font-style:italic;">
                                                    <i class="fa-solid fa-circle" style="color:#0b6cb3"></i> Dự báo AI &nbsp;&nbsp;
                                                    <i class="fa-solid fa-circle" style="color:#f97316"></i> Thực tế đo được
                                                </p>
                                            </div>

                                            <!-- Detail table -->
                                            <div class="form-card" style="margin-bottom:1.5rem;">
                                                <h3 class="card-title" style="margin-bottom:0.9rem;">
                                                    <i class="fa-solid fa-table" style="color:var(--primary-color)"></i>
                                                    Bảng chi tiết
                                                </h3>
                                                <div style="overflow-x:auto;">
                                                    <table id="compDetailTable" style="width:100%; border-collapse:collapse; font-size:0.87rem;">
                                                        <thead>
                                                            <tr style="background:rgba(11,108,179,0.06); text-align:left;">
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">Tháng</th>
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">Dự báo AI (mm)</th>
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">Thực tế (mm)</th>
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">Sai lệch (mm)</th>
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">% Sai số</th>
                                                                <th style="padding:0.6rem 1rem; font-weight:600;">% Chính xác</th>
                                                            </tr>
                                                        </thead>
                                                        <tbody id="compDetailBody"></tbody>
                                                    </table>
                                                </div>
                                            </div>

                                        </div>
                                    </div>

                            </c:if>

                        </main>
                    </div>

                    <script>
                        document.getElementById('forecastForm').addEventListener('submit', function () {
                            document.getElementById('loadingOverlay').classList.add('active');
                        });

                        /* ═══════════════════════════════════════════════════════
                         *  COMPARISON FEATURE — Client-side CSV upload & analysis
                         * ═══════════════════════════════════════════════════════ */
                        (function () {
                            // Only run when the forecast result is present on the page
                            var analyzeBtn    = document.getElementById('analyzeBtn');
                            var fileInput     = document.getElementById('actualDataFile');
                            var uploadZone    = document.getElementById('uploadZone');
                            var uploadError   = document.getElementById('uploadError');
                            var selectedName  = document.getElementById('selectedFileName');
                            var clearBtn      = document.getElementById('clearCompBtn');

                            if (!analyzeBtn) return; // page rendered without forecast result

                            // ── Predicted value injected by JSP ──
                            var PREDICTED_MONTH  = '${forecast.forecastMonth}';
                            var PREDICTED_RAIN   = parseFloat('${forecast.predictedRainfall}') || 0;
                            var REGION_NAME      = '${selectedRegion}';

                            // ── State ──
                            var parsedRows = [];          // [{date, actual}]
                            var compChartInst = null;     // Chart.js instance

                            // ── File input change ──
                            fileInput.addEventListener('change', function () {
                                var file = fileInput.files[0];
                                if (!file) return;
                                if (!file.name.toLowerCase().endsWith('.csv')) {
                                    showError('Vui lòng chọn file định dạng .csv');
                                    return;
                                }
                                selectedName.textContent = '📄 ' + file.name;
                                selectedName.style.display = 'block';
                                hideError();
                                var reader = new FileReader();
                                reader.onload = function (e) {
                                    var rows = parseCSV(e.target.result);
                                    if (rows.length === 0) {
                                        showError('File CSV rỗng hoặc không đúng định dạng. Cần 2 cột: date, actual_rainfall');
                                        analyzeBtn.disabled = true;
                                        return;
                                    }
                                    parsedRows = rows;
                                    analyzeBtn.disabled = false;
                                };
                                reader.readAsText(file);
                            });

                            // ── Drag & drop ──
                            uploadZone.addEventListener('dragover', function (e) {
                                e.preventDefault();
                                uploadZone.classList.add('drag-over');
                            });
                            uploadZone.addEventListener('dragleave', function () {
                                uploadZone.classList.remove('drag-over');
                            });
                            uploadZone.addEventListener('drop', function (e) {
                                e.preventDefault();
                                uploadZone.classList.remove('drag-over');
                                var dt   = e.dataTransfer;
                                var file = dt && dt.files && dt.files[0];
                                if (file) {
                                    fileInput.files = dt.files; // won't work on Firefox but fine
                                    var evt = new Event('change');
                                    // Trigger manually if files assigned failed
                                    var reader = new FileReader();
                                    if (!file.name.toLowerCase().endsWith('.csv')) {
                                        showError('Vui lòng chọn file định dạng .csv');
                                        return;
                                    }
                                    selectedName.textContent = '📄 ' + file.name;
                                    selectedName.style.display = 'block';
                                    hideError();
                                    reader.onload = function (e2) {
                                        var rows = parseCSV(e2.target.result);
                                        if (rows.length === 0) {
                                            showError('File CSV rỗng hoặc không đúng định dạng.');
                                            analyzeBtn.disabled = true;
                                            return;
                                        }
                                        parsedRows = rows;
                                        analyzeBtn.disabled = false;
                                    };
                                    reader.readAsText(file);
                                }
                            });

                            // ── Parse CSV & Aggregate by Month ──
                            function parseCSV(text) {
                                var lines  = text.trim().split(/\r?\n/);
                                var monthlySums = {}; // Map: monthKey -> { monthKey, actual: sum(rainfall) }
                                var header = [];
                                
                                for (var i = 0; i < lines.length; i++) {
                                    var cols = lines[i].split(',').map(function(c){ return c.trim().replace(/^"|"/g,''); });
                                    if (i === 0) {
                                        header = cols.map(function(c){ return c.toLowerCase(); });
                                        continue;
                                    }
                                    if (cols.length < 2) continue;
                                    
                                    var dateIdx = header.indexOf('date') > -1 ? header.indexOf('date') : header.indexOf('timestamp');
                                    var rainIdx = -1;
                                    ['actual_rainfall', 'rainfall', 'prcp', 'y', 'rainfall_mm'].forEach(function(col) {
                                        if (rainIdx < 0 && header.indexOf(col) > -1) rainIdx = header.indexOf(col);
                                    });
                                    if (dateIdx < 0) dateIdx = 0;
                                    if (rainIdx < 0) rainIdx = 1;
                                    
                                    var dateVal = cols[dateIdx] || '';
                                    var rainVal = parseFloat(cols[rainIdx]);
                                    if (!dateVal || isNaN(rainVal)) continue;
                                    
                                    var parsed = parseDateDetails(dateVal);
                                    if (parsed) {
                                        var mKey = parsed.monthKey;
                                        if (!monthlySums[mKey]) monthlySums[mKey] = { rawDate: mKey, monthKey: mKey, actual: 0 };
                                        monthlySums[mKey].actual += rainVal;
                                    }
                                }
                                
                                // Convert map to array and sort chronologically
                                var result = Object.keys(monthlySums).map(k => monthlySums[k]).sort(function(a, b) {
                                    return a.monthKey.localeCompare(b.monthKey);
                                });
                                return result;
                            }

                            function parseDateDetails(d) {
                                // Accept: YYYY-MM, YYYY-MM-DD, YYYY/MM, etc.
                                var m = d.match(/(\d{4})[\-\/](\d{1,2})(?:[\-\/](\d{1,2}))?(?:\s|$)/);
                                if (!m) return null;
                                var yr = m[1];
                                var mo = m[2].length === 1 ? '0' + m[2] : m[2];
                                return { monthKey: yr + '-' + mo };
                            }

                            // ── Main run ──
                            window.runComparison = function () {
                                if (!parsedRows.length) return;
                                hideError();

                                // Build dataset: all aggregated CSV rows + predicted for matching month
                                // We are treating everything on a monthly basis now (Total SUM)
                                var chartLabels   = [];
                                var predictedArr  = [];
                                var actualArr     = [];

                                var multiRows = [];
                                var hasAnyMatch = false;

                                parsedRows.forEach(function (r) {
                                    chartLabels.push(r.rawDate);
                                    
                                    // For visual display format nicely
                                    // r.actual represents the Total Aggregated Rainfall for this month
                                    actualArr.push(parseFloat(r.actual.toFixed(1)));
                                    
                                    if (r.monthKey === PREDICTED_MONTH) {
                                        hasAnyMatch = true;
                                        var pVal = PREDICTED_RAIN; // Full monthly predicted sum
                                        predictedArr.push(pVal);
                                        multiRows.push({ date: r.rawDate, predicted: pVal, actual: parseFloat(r.actual.toFixed(1)) });
                                    } else {
                                        predictedArr.push(null);
                                    }
                                });

                                // If predicted month NOT in CSV, add it at the front
                                if (!hasAnyMatch) {
                                    chartLabels.unshift(PREDICTED_MONTH + ' ⭐');
                                    actualArr.unshift(null);
                                    predictedArr.unshift(PREDICTED_RAIN);
                                }

                                // Render chart
                                renderCompChart(chartLabels, predictedArr, actualArr);

                                if (multiRows.length === 0) {
                                    // No month matched — show warning but still render chart
                                    showError('⚠️ Không tìm thấy dữ liệu cho ' + PREDICTED_MONTH + ' trong CSV. Biểu đồ hiển thị toàn bộ dữ liệu CSV nhưng không thể tính độ chính xác.');
                                    document.getElementById('metricsGrid').innerHTML = '';
                                    document.getElementById('compDetailBody').innerHTML = '';
                                } else {
                                    renderMetrics(multiRows);
                                    renderDetailTable(multiRows);
                                }

                                document.getElementById('comparisonResults').style.display = 'block';
                                clearBtn.style.display = 'inline-flex';

                                // Smooth scroll to results
                                setTimeout(function () {
                                    document.getElementById('comparisonResults').scrollIntoView({ behavior: 'smooth', block: 'start' });
                                }, 150);
                            };

                            window.clearComparison = function () {
                                document.getElementById('comparisonResults').style.display = 'none';
                                clearBtn.style.display  = 'none';
                                analyzeBtn.disabled     = true;
                                fileInput.value         = '';
                                selectedName.style.display = 'none';
                                parsedRows = [];
                                if (compChartInst) { compChartInst.destroy(); compChartInst = null; }
                                hideError();
                            };

                            // ── Render Chart ──
                            function renderCompChart(labels, predicted, actual) {
                                if (compChartInst) { compChartInst.destroy(); compChartInst = null; }
                                var ctx = document.getElementById('comparisonChart').getContext('2d');
                                compChartInst = new Chart(ctx, {
                                    type: 'line',
                                    data: {
                                        labels: labels,
                                        datasets: [
                                            {
                                                label: 'Dự báo AI (mm)',
                                                data: predicted,
                                                borderColor: '#0b6cb3',
                                                backgroundColor: 'rgba(11,108,179,0.08)',
                                                pointBackgroundColor: '#0b6cb3',
                                                pointRadius: 5,
                                                pointHoverRadius: 7,
                                                borderWidth: 2.5,
                                                tension: 0.4,
                                                fill: false,
                                                spanGaps: true
                                            },
                                            {
                                                label: 'Thực tế (mm)',
                                                data: actual,
                                                borderColor: '#f97316',
                                                backgroundColor: 'rgba(249,115,22,0.08)',
                                                pointBackgroundColor: '#f97316',
                                                pointRadius: 5,
                                                pointHoverRadius: 7,
                                                borderWidth: 2.5,
                                                tension: 0.4,
                                                fill: false,
                                                spanGaps: true
                                            }
                                        ]
                                    },
                                    options: {
                                        responsive: true,
                                        interaction: { intersect: false, mode: 'index' },
                                        plugins: {
                                            legend: {
                                                display: true,
                                                position: 'top',
                                                labels: { usePointStyle: true, padding: 16, font: { size: 12 } }
                                            },
                                            tooltip: {
                                                callbacks: {
                                                    label: function (ctx2) {
                                                        if (ctx2.parsed.y === null) return ctx2.dataset.label + ': N/A';
                                                        return ctx2.dataset.label + ': ' + ctx2.parsed.y.toFixed(1) + ' mm';
                                                    }
                                                }
                                            }
                                        },
                                        scales: {
                                            y: {
                                                beginAtZero: true,
                                                title: { display: true, text: 'Lượng mưa (mm)' },
                                                grid: { color: 'rgba(0,0,0,0.05)' }
                                            },
                                            x: { grid: { display: false } }
                                        }
                                    }
                                });
                            }

                            // ── Render Metrics ──
                            function renderMetrics(rows) {
                                var totalPredicted = 0;
                                var totalActual = 0;
                                rows.forEach(function(r) {
                                    totalPredicted += r.predicted;
                                    totalActual += r.actual;
                                });

                                var predicted = totalPredicted;
                                var actual    = totalActual;
                                var mae       = Math.abs(actual - predicted);
                                // Limit denominator to 50 so dry months don't get punished too hard for small mm misses.
                                var pctErr    = actual > 0 ? (mae / Math.max(actual, 50) * 100) : (mae > 20 ? 100 : 0);
                                var pctAcc    = Math.max(0, 100 - pctErr);

                                // Rating
                                var rating, badgeClass, ratingIcon;
                                if (pctAcc >= 90) {
                                    rating = 'Xuất sắc'; badgeClass = 'badge-excellent'; ratingIcon = '🏆';
                                } else if (pctAcc >= 75) {
                                    rating = 'Tốt';       badgeClass = 'badge-good';      ratingIcon = '✅';
                                } else if (pctAcc >= 55) {
                                    rating = 'Khá';       badgeClass = 'badge-fair';      ratingIcon = '⚠️';
                                } else {
                                    rating = 'Cần cải thiện'; badgeClass = 'badge-poor';  ratingIcon = '❌';
                                }

                                var grid = document.getElementById('metricsGrid');
                                grid.innerHTML =
                                    '<div class="metric-box blue" style="animation-delay:0s">' +
                                        '<div class="metric-label"><i class="fa-solid fa-droplet"></i> Dự báo AI (Tổng cộng)</div>' +
                                        '<div class="metric-value">' + predicted.toFixed(1) + '<span style="font-size:1rem;font-weight:400"> mm</span></div>' +
                                        '<div class="metric-sub">Trong các ngày được nạp</div>' +
                                    '</div>' +
                                    '<div class="metric-box amber" style="animation-delay:0.08s">' +
                                        '<div class="metric-label"><i class="fa-solid fa-ruler"></i> Thực tế</div>' +
                                        '<div class="metric-value">' + actual.toFixed(1) + '<span style="font-size:1rem;font-weight:400"> mm</span></div>' +
                                        '<div class="metric-sub">Dữ liệu đo thực</div>' +
                                    '</div>' +
                                    '<div class="metric-box purple" style="animation-delay:0.16s">' +
                                        '<div class="metric-label"><i class="fa-solid fa-triangle-exclamation"></i> Sai số MAE</div>' +
                                        '<div class="metric-value">' + mae.toFixed(1) + '<span style="font-size:1rem;font-weight:400"> mm</span></div>' +
                                        '<div class="metric-sub">Chênh lệch tuyệt đối</div>' +
                                    '</div>' +
                                    '<div class="metric-box green" style="animation-delay:0.24s">' +
                                        '<div class="metric-label"><i class="fa-solid fa-bullseye"></i> Độ chính xác</div>' +
                                        '<div class="metric-value">' + pctAcc.toFixed(1) + '<span style="font-size:1rem;font-weight:400">%</span></div>' +
                                        '<div><span class="accuracy-badge ' + badgeClass + '">' + ratingIcon + ' ' + rating + '</span></div>' +
                                    '</div>';
                            }

                            // ── Render Detail Table ──
                            function renderDetailTable(rows) {
                                var tbody = document.getElementById('compDetailBody');
                                var html  = '';
                                rows.forEach(function (r, idx) {
                                    var mae    = Math.abs(r.actual - r.predicted);
                                    var pctErr = r.actual > 0 ? (mae / Math.max(r.actual, 50) * 100) : (mae > 20 ? 100 : 0);
                                    var pctAcc = Math.max(0, 100 - pctErr);
                                    var errColor = pctErr < 10 ? '#059669' : pctErr < 25 ? '#b45309' : '#dc2626';
                                    var accColor = pctAcc >= 90 ? '#059669' : pctAcc >= 75 ? '#2563eb' : pctAcc >= 55 ? '#b45309' : '#dc2626';
                                    html += '<tr style="border-bottom:1px solid rgba(0,0,0,0.06); ' + (idx % 2 === 1 ? 'background:rgba(0,0,0,0.02);' : '') + '">' +
                                        '<td style="padding:0.5rem 1rem; font-weight:600;">' + r.date + '</td>' +
                                        '<td style="padding:0.5rem 1rem; color:#0b6cb3; font-weight:600;">' + r.predicted.toFixed(1) + ' mm</td>' +
                                        '<td style="padding:0.5rem 1rem; color:#f97316; font-weight:600;">' + r.actual.toFixed(1) + ' mm</td>' +
                                        '<td style="padding:0.5rem 1rem;">' + (r.actual > r.predicted ? '+' : '') + (r.actual - r.predicted).toFixed(1) + ' mm</td>' +
                                        '<td style="padding:0.5rem 1rem; color:' + errColor + '; font-weight:600;">' + pctErr.toFixed(1) + '%</td>' +
                                        '<td style="padding:0.5rem 1rem; color:' + accColor + '; font-weight:700;">' + pctAcc.toFixed(1) + '%</td>' +
                                    '</tr>';
                                });
                                tbody.innerHTML = html;
                            }

                            // ── Helpers ──
                            function labelForMonth(str) {
                                var parts = (str || '').split('-');
                                if (parts.length < 2) return str;
                                var names = ['Tháng 1','Tháng 2','Tháng 3','Tháng 4','Tháng 5','Tháng 6',
                                             'Tháng 7','Tháng 8','Tháng 9','Tháng 10','Tháng 11','Tháng 12'];
                                var mo = parseInt(parts[1]) - 1;
                                return (names[mo] || parts[1]) + '/' + parts[0];
                            }

                            function showError(msg) {
                                uploadError.textContent = msg;
                                uploadError.style.display = 'block';
                            }
                            function hideError() {
                                uploadError.style.display = 'none';
                            }

                        })();
                    </script>
                    <!-- ── Upgrade Modal ── -->
                    <div id="upgradeModal" style="display:none;position:fixed;inset:0;z-index:9999;
            background:rgba(15,23,42,0.55);backdrop-filter:blur(4px);
            align-items:center;justify-content:center;">
                        <div style="background:#fff;border-radius:18px;padding:2.5rem 2rem;max-width:780px;width:94%;
                box-shadow:0 25px 60px rgba(0,0,0,0.2);position:relative;max-height:90vh;overflow-y:auto;">
                            <button onclick="closeUpgradeModal()" style="position:absolute;top:1rem;right:1.2rem;
                    background:none;border:none;font-size:1.5rem;cursor:pointer;color:#94a3b8;">×</button>
                            <div style="text-align:center;margin-bottom:1.5rem;">
                                <i class="fa-solid fa-crown"
                                    style="font-size:2rem;color:#f59e0b;margin-bottom:0.5rem;"></i>
                                <h2 style="margin:0;font-size:1.6rem;">Upgrade to Pro</h2>
                                <p style="color:#64748b;font-size:0.9rem;margin-top:0.4rem;">Unlock AI Forecasting &amp;
                                    Chatbot</p>
                            </div>
                            <div style="display:grid;grid-template-columns:repeat(auto-fit, minmax(220px, 1fr));gap:1rem;">
                                <div style="border:1.5px solid #e2e8f0;border-radius:12px;padding:1.25rem;">
                                    <h3 style="font-size:1rem;margin:0 0 0.5rem;">Free Tier</h3>
                                    <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">0đ<span
                                            style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/month</span></div>
                                    <ul
                                        style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Historical Data
                                        </li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Basic Charts</li>
                                        <li style="color:#94a3b8;"><i class="fa-solid fa-xmark"
                                                style="color:#ef4444;"></i> AI Forecasting</li>
                                        <li style="color:#94a3b8;"><i class="fa-solid fa-xmark"
                                                style="color:#ef4444;"></i> AI Chatbot</li>
                                    </ul>
                                    <span
                                        style="display:block;text-align:center;padding:0.5rem;border:1.5px solid #e2e8f0;border-radius:8px;color:#94a3b8;font-size:0.85rem;">Current
                                        Plan</span>
                                </div>
                                <div
                                    style="border:2px solid #0b6cb3;border-radius:12px;padding:1.25rem;position:relative;background:rgba(11,108,179,0.03);">
                                    <span
                                        style="position:absolute;top:-11px;left:50%;transform:translateX(-50%);
                            background:#0b6cb3;color:#fff;font-size:0.72rem;font-weight:700;padding:2px 10px;border-radius:999px;">POPULAR</span>
                                    <h3 style="font-size:1rem;margin:0 0 0.5rem;color:#0b6cb3;">Pro Monthly</h3>
                                    <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;color:#0b6cb3;">
                                        50k<span style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/month</span>
                                    </div>
                                    <ul
                                        style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Free features
                                        </li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> AI Forecasting</li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> AI Chatbot</li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Risk Warnings</li>
                                    </ul>
                                    <form action="PaymentServlet" method="GET">
                                        <input type="hidden" name="packageId" value="2">
                                        <button type="submit"
                                            style="width:100%;background:#0b6cb3;color:#fff;border:none;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade
                                            Now</button>
                                    </form>
                                </div>
                                <div style="border:1.5px solid #e2e8f0;border-top:4px solid #8b5cf6;border-radius:12px;padding:1.25rem;position:relative;">
                                    <span
                                        style="position:absolute;top:-11px;left:50%;transform:translateX(-50%);
                                background: #8b5cf6;color:#fff;font-size:0.72rem;font-weight:700;
                                padding:3px 12px;border-radius:999px; box-shadow: 0 4px 10px rgba(139,92,246,0.3);">BEST VALUE</span>
                                    <h3 style="font-size:1rem;margin:0 0 0.5rem;">Pro Quarterly</h3>
                                    <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">130k<span
                                            style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/3 months</span></div>
                                    <ul
                                        style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Pro Monthly Features</li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Save ~20k vs Monthly</li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Priority Support</li>
                                    </ul>
                                    <form action="PaymentServlet" method="GET">
                                        <input type="hidden" name="packageId" value="3">
                                        <button type="submit"
                                            style="width:100%;background:#8b5cf6;color:#fff;border:none;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade
                                            Quarterly</button>
                                    </form>
                                </div>
                                <div style="border:1.5px solid #e2e8f0;border-radius:12px;padding:1.25rem;">
                                    <h3 style="font-size:1rem;margin:0 0 0.5rem;">Pro Yearly</h3>
                                    <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">500k<span
                                            style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/year</span></div>
                                    <ul
                                        style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Pro features
                                        </li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Save 100k/year</li>
                                        <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Priority Support
                                        </li>
                                    </ul>
                                    <form action="PaymentServlet" method="GET">
                                        <input type="hidden" name="packageId" value="4">
                                        <button type="submit"
                                            style="width:100%;background:#fff;color:#374151;border:1.5px solid #e2e8f0;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade
                                            Yearly</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </div>
                    <script>
                        function openUpgradeModal() { var m = document.getElementById('upgradeModal'); m.style.display = 'flex'; document.body.style.overflow = 'hidden'; }
                        function closeUpgradeModal() { var m = document.getElementById('upgradeModal'); m.style.display = 'none'; document.body.style.overflow = ''; }
                        document.getElementById('upgradeModal').addEventListener('click', function (e) { if (e.target === this) closeUpgradeModal(); });
                    </script>

                    <jsp:include page="ai_chat_widget.jsp" />
                </body>

                </html>
