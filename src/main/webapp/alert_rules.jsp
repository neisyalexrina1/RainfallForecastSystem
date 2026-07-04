<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cảnh Báo Mưa - Rainfall Analytics</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
<div class="dashboard-container">
    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-header">
            <a href="index.jsp" class="logo"><i class="fa-solid fa-cloud-rain"></i> Rainfall Analytics</a>
        </div>
        <ul class="sidebar-menu">
            <li><a href="DashboardServlet"><i class="fa-solid fa-chart-pie"></i> Dashboard</a></li>
            <li><a href="DashboardServlet?stations=true"><i class="fa-solid fa-broadcast-tower"></i> Stations</a></li>
            <li><a href="DashboardServlet?history=true"><i class="fa-solid fa-clock-rotate-left"></i> Historical Data</a></li>
            <li><a href="compare"><i class="fa-solid fa-code-compare"></i> Compare Stations</a></li>
            <li><a href="alerts" class="active"><i class="fa-solid fa-bell"></i> Alert Rules</a></li>
                <li><a href="cart"><i class="fa-solid fa-cart-shopping"></i> Report Cart</a></li>
            <c:choose>
                <c:when test="${sessionScope.user.tier == 'Pro' || sessionScope.user.role == 'Admin'}">
                    <li><a href="ForecastServlet"><i class="fa-solid fa-wand-magic-sparkles"></i> AI Forecast</a></li>
                    <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot</a></li>
                </c:when>
                <c:otherwise>
                    <li><a href="DashboardServlet?upgradeRequired=true" style="opacity:0.55;" title="Pro feature"><i class="fa-solid fa-lock" style="font-size:0.8em;"></i> AI Forecast</a></li>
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
                <h1><i class="fa-solid fa-bell" style="color:var(--warning-color);"></i> Cảnh Báo Lượng Mưa</h1>
                <p class="text-muted">Đặt ngưỡng lượng mưa — hệ thống sẽ gửi email khi dự báo vượt ngưỡng</p>
            </div>
            <div class="user-profile">
                <span class="badge ${sessionScope.user.tier == 'Pro' ? 'badge-pro' : 'badge-free'}">${sessionScope.user.tier} Plan</span>
            </div>
        </header>

        <!-- Create New Alert Rule Form -->
        <div class="card mb-4">
            <h3 class="card-title"><i class="fa-solid fa-plus-circle" style="color:var(--primary-color);"></i> Tạo Cảnh Báo Mới</h3>
            <form action="alerts" method="POST" style="display:flex; gap:1rem; flex-wrap:wrap; align-items:flex-end; margin-top:1rem;">
                <input type="hidden" name="action" value="create">
                <div>
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Trạm khí tượng</label>
                    <select name="stationId" class="form-control" style="width:200px;" required>
                        <c:forEach var="st" items="${stationList}">
                            <option value="${st.stationID}">${st.stationName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Điều kiện</label>
                    <select name="condition" class="form-control" style="width:130px;" required>
                        <option value=">">> vượt mức</option>
                        <option value="<">< xuống dưới</option>
                    </select>
                </div>
                <div>
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Ngưỡng (mm)</label>
                    <input type="number" name="thresholdMM" class="form-control" style="width:130px;" min="0" step="0.1" placeholder="vd: 150" required>
                </div>
                <div>
                    <button type="submit" class="btn btn-primary"><i class="fa-solid fa-bell-plus"></i> Tạo Cảnh Báo</button>
                </div>
            </form>
            <p class="text-muted mt-2" style="font-size:0.82rem;"><i class="fa-solid fa-info-circle"></i> Email cảnh báo sẽ được gửi đến <strong>${sessionScope.user.email}</strong> khi dự báo AI kích hoạt ngưỡng.</p>
        </div>

        <!-- Alert Rules List -->
        <div class="card" style="overflow-x:auto;">
            <h3 class="card-title mb-4"><i class="fa-solid fa-list-check"></i> Danh Sách Cảnh Báo</h3>
            <c:choose>
                <c:when test="${empty alertRules}">
                    <div style="text-align:center; padding:3rem; color:var(--text-muted);">
                        <i class="fa-solid fa-bell-slash" style="font-size:3rem; opacity:0.3; margin-bottom:1rem;"></i>
                        <p style="font-size:0.95rem;">Chưa có cảnh báo nào. Tạo cảnh báo đầu tiên ở trên!</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <table style="width:100%; border-collapse:collapse;">
                        <thead>
                            <tr>
                                <th style="padding:1rem; border-bottom:2px solid var(--border-color); text-align:left; font-weight:600;">Trạm</th>
                                <th style="padding:1rem; border-bottom:2px solid var(--border-color); text-align:center; font-weight:600;">Điều kiện</th>
                                <th style="padding:1rem; border-bottom:2px solid var(--border-color); text-align:center; font-weight:600;">Ngưỡng (mm)</th>
                                <th style="padding:1rem; border-bottom:2px solid var(--border-color); text-align:center; font-weight:600;">Trạng thái</th>
                                <th style="padding:1rem; border-bottom:2px solid var(--border-color); text-align:center; font-weight:600;">Hành động</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="rule" items="${alertRules}">
                                <tr style="border-bottom:1px solid var(--border-color);">
                                    <td style="padding:1rem; font-weight:600;">
                                        <i class="fa-solid fa-broadcast-tower" style="color:var(--primary-color); margin-right:0.4rem;"></i>
                                        Trạm #${rule.stationID}
                                    </td>
                                    <td style="padding:1rem; text-align:center;">
                                        <span style="background:${rule.condition == '>' ? 'rgba(239,68,68,0.1)' : 'rgba(59,130,246,0.1)'}; color:${rule.condition == '>' ? 'var(--danger-color)' : 'var(--info-color)'}; padding:0.25rem 0.75rem; border-radius:999px; font-weight:700; font-size:0.85rem;">
                                            ${rule.condition} (${rule.condition == '>' ? 'Vượt mức' : 'Xuống dưới'})
                                        </span>
                                    </td>
                                    <td style="padding:1rem; text-align:center; font-size:1.1rem; font-weight:700; color:var(--text-primary);">${rule.thresholdMM} mm</td>
                                    <td style="padding:1rem; text-align:center;">
                                        <c:choose>
                                            <c:when test="${rule.active}">
                                                <span style="background:rgba(16,185,129,0.1); color:#10b981; padding:0.25rem 0.75rem; border-radius:999px; font-weight:600; font-size:0.82rem;"><i class="fa-solid fa-circle-check"></i> Đang bật</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span style="background:rgba(148,163,184,0.1); color:var(--text-muted); padding:0.25rem 0.75rem; border-radius:999px; font-weight:600; font-size:0.82rem;"><i class="fa-solid fa-circle-pause"></i> Tắt</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td style="padding:1rem; text-align:center; display:flex; gap:0.5rem; justify-content:center;">
                                        <!-- Toggle -->
                                        <form action="alerts" method="POST" style="display:inline;">
                                            <input type="hidden" name="action" value="toggle">
                                            <input type="hidden" name="alertId" value="${rule.alertID}">
                                            <button type="submit" class="btn btn-outline" style="padding:0.35rem 0.7rem; font-size:0.82rem;" title="${rule.active ? 'Tắt cảnh báo' : 'Bật cảnh báo'}">
                                                <i class="fa-solid ${rule.active ? 'fa-toggle-on' : 'fa-toggle-off'}" style="color:${rule.active ? '#10b981' : 'var(--text-muted)'};"></i>
                                            </button>
                                        </form>
                                        <!-- Delete -->
                                        <form action="alerts" method="POST" style="display:inline;" onsubmit="return confirm('Xóa cảnh báo này?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="alertId" value="${rule.alertID}">
                                            <button type="submit" class="btn btn-outline" style="padding:0.35rem 0.7rem; font-size:0.82rem; color:var(--danger-color);" title="Xóa">
                                                <i class="fa-solid fa-trash"></i>
                                            </button>
                                        </form>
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
<!-- Upgrade Modal -->
<div id="upgradeModal" style="display:none;position:fixed;inset:0;z-index:9999;background:rgba(15,23,42,0.55);backdrop-filter:blur(4px);align-items:center;justify-content:center;">
    <div style="background:#fff;border-radius:18px;padding:2.5rem 2rem;max-width:780px;width:94%;box-shadow:0 25px 60px rgba(0,0,0,0.2);position:relative;max-height:90vh;overflow-y:auto;">
        <button onclick="closeUpgradeModal()" style="position:absolute;top:1rem;right:1.2rem;background:none;border:none;font-size:1.5rem;cursor:pointer;color:#94a3b8;">&times;</button>
        <div style="text-align:center;margin-bottom:1.5rem;">
            <i class="fa-solid fa-crown" style="font-size:2rem;color:#f59e0b;margin-bottom:0.5rem;"></i>
            <h2 style="margin:0;font-size:1.6rem;">Upgrade to Pro</h2>
            <p style="color:#64748b;font-size:0.9rem;margin-top:0.4rem;">Unlock AI Forecasting &amp; Full Chatbot</p>
        </div>
        <div style="display:grid;grid-template-columns:repeat(auto-fit, minmax(220px, 1fr));gap:1rem;">
            <div style="border:1.5px solid #e2e8f0;border-radius:12px;padding:1.25rem;">
                <h3 style="font-size:1rem;margin:0 0 0.5rem;">Free Tier</h3>
                <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">0đ<span style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/month</span></div>
                <ul style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Historical Data</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Basic Charts</li>
                    <li style="color:#94a3b8;"><i class="fa-solid fa-xmark" style="color:#ef4444;"></i> AI Forecasting</li>
                    <li style="color:#94a3b8;"><i class="fa-solid fa-xmark" style="color:#ef4444;"></i> Full AI Chatbot</li>
                </ul>
                <span style="display:block;text-align:center;padding:0.5rem;border:1.5px solid #e2e8f0;border-radius:8px;color:#94a3b8;font-size:0.85rem;">Current Plan</span>
            </div>
            <div style="border:2px solid #0b6cb3;border-radius:12px;padding:1.25rem;position:relative;background:rgba(11,108,179,0.03);box-shadow:0 0 20px rgba(11,108,179,0.15);transform:scale(1.02);">
                <span style="position:absolute;top:-11px;left:50%;transform:translateX(-50%);background:linear-gradient(135deg,#0b6cb3 0%,#4490d1 100%);color:#fff;font-size:0.72rem;font-weight:700;padding:3px 12px;border-radius:999px;">POPULAR</span>
                <h3 style="font-size:1rem;margin:0 0 0.5rem;color:#0b6cb3;">Pro Monthly</h3>
                <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;color:#0b6cb3;">50k<span style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/month</span></div>
                <ul style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Free features</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> AI Forecasting</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Full AI Chatbot</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Risk Warnings</li>
                </ul>
                <form action="PaymentServlet" method="GET"><input type="hidden" name="packageId" value="2">
                    <button type="submit" style="width:100%;background:#0b6cb3;color:#fff;border:none;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade Now</button>
                </form>
            </div>
            <div style="border:1.5px solid #e2e8f0;border-top:4px solid #8b5cf6;border-radius:12px;padding:1.25rem;position:relative;">
                <span style="position:absolute;top:-11px;left:50%;transform:translateX(-50%);background:#8b5cf6;color:#fff;font-size:0.72rem;font-weight:700;padding:3px 12px;border-radius:999px;">BEST VALUE</span>
                <h3 style="font-size:1rem;margin:0 0 0.5rem;">Pro Quarterly</h3>
                <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">130k<span style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/3 months</span></div>
                <ul style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Pro Monthly</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Save ~20k vs Monthly</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Priority Support</li>
                </ul>
                <form action="PaymentServlet" method="GET"><input type="hidden" name="packageId" value="3">
                    <button type="submit" style="width:100%;background:#8b5cf6;color:#fff;border:none;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade Quarterly</button>
                </form>
            </div>
            <div style="border:1.5px solid #e2e8f0;border-radius:12px;padding:1.25rem;">
                <h3 style="font-size:1rem;margin:0 0 0.5rem;">Pro Yearly</h3>
                <div style="font-size:1.8rem;font-weight:800;margin-bottom:1rem;">500k<span style="font-size:0.9rem;font-weight:400;color:#94a3b8;">/year</span></div>
                <ul style="list-style:none;padding:0;margin:0 0 1.2rem;font-size:0.87rem;display:flex;flex-direction:column;gap:5px;">
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> All Pro features</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Save 100k/year</li>
                    <li><i class="fa-solid fa-check" style="color:#10b981;"></i> Priority Support</li>
                </ul>
                <form action="PaymentServlet" method="GET"><input type="hidden" name="packageId" value="4">
                    <button type="submit" style="width:100%;background:#fff;color:#374151;border:1.5px solid #e2e8f0;border-radius:8px;padding:0.55rem;font-weight:600;font-size:0.9rem;cursor:pointer;">Upgrade Yearly</button>
                </form>
            </div>
        </div>
    </div>
</div>
<script>
    function openUpgradeModal() { var m=document.getElementById('upgradeModal'); m.style.display='flex'; document.body.style.overflow='hidden'; }
    function closeUpgradeModal() { var m=document.getElementById('upgradeModal'); m.style.display='none'; document.body.style.overflow=''; }
    document.getElementById('upgradeModal').addEventListener('click', function(e){ if(e.target===this) closeUpgradeModal(); });
</script>
<jsp:include page="ai_chat_widget.jsp" />
</body>
</html>
