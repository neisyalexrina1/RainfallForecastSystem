<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ Báo Cáo — Rainfall Analytics</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .cart-container { max-width: 1000px; margin: 0 auto; padding-top: 1rem; }
        .tab-nav { display: flex; gap: 1rem; border-bottom: 1px solid var(--border-color); margin-bottom: 2rem; }
        .tab-link { padding: 0.75rem 1.5rem; color: var(--text-muted); font-weight: 500; border-bottom: 2px solid transparent; transition: all 0.2s; font-size: 0.95rem; }
        .tab-link:hover { color: var(--primary-color); text-decoration: none; }
        .tab-link.active { color: var(--primary-color); border-bottom-color: var(--primary-color); font-weight: 600; }
        
        .add-form { background: var(--bg-white); border: 1px solid var(--border-color); border-radius: 12px; padding: 24px; margin-bottom: 32px; box-shadow: var(--shadow-sm); }
        .add-form h2 { font-size: 1.1rem; font-weight: 600; margin-bottom: 16px; color: var(--text-main); }
        .form-row { display: grid; grid-template-columns: 1fr 1fr 1fr 1fr auto; gap: 16px; align-items: end; }
        .form-group label { font-size: 0.85rem; color: var(--text-muted); display: block; margin-bottom: 6px; font-weight: 500; }
        .form-group select, .form-group input {
            width: 100%; border: 1px solid var(--border-color); color: var(--text-main);
            border-radius: 8px; padding: 9px 12px; font-size: 0.9rem; background: var(--bg-white);
        }
        .btn-danger { background: var(--danger-color); color: #fff; border: none; padding: 6px 14px; font-size: 0.8rem; border-radius: 6px; cursor: pointer; }
        .btn-danger:hover { background: #c82333; }
        .btn-checkout { background: var(--primary-color); color: #fff; padding: 10px 20px; font-size: 0.95rem; }
        .btn-checkout:hover { background: var(--primary-dark); }
        
        .cart-table { width: 100%; border-collapse: collapse; margin-bottom: 24px; background: var(--bg-white); border-radius: 12px; overflow: hidden; box-shadow: var(--shadow-sm); border: 1px solid var(--border-color); }
        .cart-table th { background: rgba(0,0,0,0.02); color: var(--text-muted); font-size: 0.8rem; font-weight: 600; text-transform: uppercase; padding: 14px 16px; text-align: left; border-bottom: 1px solid var(--border-color); }
        .cart-table td { padding: 14px 16px; border-bottom: 1px solid var(--border-color); font-size: 0.9rem; vertical-align: middle; }
        .cart-table tr:last-child td { border-bottom: none; }
        
        .empty-state { text-align: center; padding: 60px 20px; color: var(--text-muted); background: var(--bg-white); border-radius: 12px; border: 1px dashed var(--border-color); }
        .empty-state i { font-size: 3rem; margin-bottom: 16px; display: block; opacity: 0.5; }
        .checkout-bar { text-align: right; margin-top: 1rem; }
        .pro-badge { background: linear-gradient(135deg, #f59e0b, #d97706); color: #fff; border-radius: 4px; font-size: 0.7rem; font-weight: 700; padding: 2px 6px; margin-left: 6px; }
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
                <li><a href="UserFeedbackServlet?action=list"><i class="fa-solid fa-comment-dots"></i> Feedback</a></li>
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
                    <a href="cart" class="tab-link active"><i class="fas fa-shopping-cart"></i> Giỏ báo cáo</a>
                    <a href="requests" class="tab-link"><i class="fas fa-list-check"></i> Yêu cầu của tôi</a>
                </div>

                <c:if test="${not empty sessionScope.cartSuccess}">
                    <div class="alert alert-success">${sessionScope.cartSuccess}</div>
                    <c:remove var="cartSuccess" scope="session"/>
                </c:if>
                <c:if test="${not empty sessionScope.cartError}">
                    <div class="alert alert-danger">${sessionScope.cartError}</div>
                    <c:remove var="cartError" scope="session"/>
                </c:if>

                <!-- Add to Cart Form -->
                <div class="add-form">
                    <h2><i class="fas fa-plus-circle"></i> Thêm báo cáo vào giỏ</h2>
                    <form method="post" action="${pageContext.request.contextPath}/cart">
                        <input type="hidden" name="action" value="add">
                        <div class="form-row">
                            <div class="form-group">
                                <label>Trạm đo</label>
                                <select name="stationID" required>
                                    <c:forEach var="s" items="${stations}">
                                        <option value="${s.stationID}">${s.stationName} (${s.region})</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Từ ngày</label>
                                <input type="date" name="fromDate" required>
                            </div>
                            <div class="form-group">
                                <label>Đến ngày</label>
                                <input type="date" name="toDate" required>
                            </div>
                            <div class="form-group">
                                <button type="submit" class="btn btn-primary" style="height: 38.5px;"><i class="fas fa-plus"></i> Thêm</button>
                            </div>
                        </div>
                    </form>
                </div>

                <!-- Cart Items -->
                <h3 style="margin-bottom: 1rem;">Giỏ của bạn (${cartCount} mục)</h3>

                <c:choose>
                    <c:when test="${empty cartItems}">
                        <div class="empty-state">
                            <i class="fas fa-inbox"></i>
                            <h4 style="margin-bottom:0.5rem; color:var(--text-main);">Giỏ báo cáo đang trống</h4>
                            <p>Thêm báo cáo từ form bên trên để bắt đầu yêu cầu dữ liệu dự báo.</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <table class="cart-table">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Trạm đo</th>
                                    <th>Khu vực</th>
                                    <th>Từ ngày</th>
                                    <th>Đến ngày</th>
                                    <th>Thêm lúc</th>
                                    <th>Xoá</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${cartItems}" varStatus="st">
                                <tr>
                                    <td>${st.index + 1}</td>
                                    <td style="font-weight: 500;"><i class="fas fa-map-marker-alt" style="color:var(--primary-color);margin-right:6px;"></i>${item.stationName}</td>
                                    <td>${item.region}</td>
                                    <td>${item.fromDate}</td>
                                    <td>${item.toDate}</td>
                                    <td style="color:var(--text-muted);font-size:.85rem;">${item.addedAt}</td>
                                    <td>
                                        <form method="post" action="${pageContext.request.contextPath}/cart" style="display:inline">
                                            <input type="hidden" name="action" value="remove">
                                            <input type="hidden" name="cartID" value="${item.cartID}">
                                            <button type="submit" class="btn-danger"><i class="fas fa-trash"></i></button>
                                        </form>
                                    </td>
                                </tr>
                                </c:forEach>
                            </tbody>
                        </table>

                        <div class="checkout-bar">
                            <form method="post" action="${pageContext.request.contextPath}/cart"
                                  onsubmit="return confirm('Xác nhận gửi ${cartCount} yêu cầu dự báo?')">
                                <input type="hidden" name="action" value="checkout">
                                <button type="submit" class="btn btn-primary btn-checkout">
                                    <i class="fas fa-paper-plane"></i> Gửi ${cartCount} yêu cầu dự báo
                                </button>
                            </form>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </main>
    </div>
<jsp:include page="ai_chat_widget.jsp" />
</body>
</html>
