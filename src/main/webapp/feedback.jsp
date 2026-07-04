<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feedback — Rainfall Analytics</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .feedback-form-card {
            background: var(--bg-white);
            border: 1px solid var(--border-color);
            border-radius: 14px;
            padding: 1.75rem 2rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-sm);
            border-top: 4px solid var(--primary-color);
        }
        .feedback-form-card h2 {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 1.2rem;
            color: var(--text-main);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 1rem;
            margin-bottom: 1rem;
        }
        .form-group { display: flex; flex-direction: column; gap: 0.4rem; }
        .form-group label { font-size: 0.82rem; font-weight: 600; color: var(--text-muted); }
        .form-group select, .form-group input, .form-group textarea {
            border: 1px solid var(--border-color);
            border-radius: 8px;
            padding: 0.55rem 0.85rem;
            font-size: 0.92rem;
            background: var(--bg-white);
            color: var(--text-main);
            font-family: inherit;
            transition: border-color 0.2s;
        }
        .form-group select:focus, .form-group input:focus, .form-group textarea:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(99,102,241,0.1);
        }
        .form-group textarea { resize: vertical; min-height: 110px; }

        .feedback-table { width: 100%; border-collapse: collapse; }
        .feedback-table th {
            background: rgba(0,0,0,0.025);
            color: var(--text-muted);
            font-size: 0.78rem;
            font-weight: 600;
            text-transform: uppercase;
            padding: 12px 16px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        .feedback-table td {
            padding: 13px 16px;
            border-bottom: 1px solid var(--border-color);
            font-size: 0.9rem;
            vertical-align: middle;
        }
        .feedback-table tr:last-child td { border-bottom: none; }
        .feedback-table tr:hover td { background: rgba(0,0,0,0.02); }

        .badge-status {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }
        .badge-new      { background: rgba(99,102,241,0.12); color: #4f46e5; }
        .badge-read     { background: rgba(245,158,11,0.12); color: #b45309; }
        .badge-resolved { background: rgba(16,185,129,0.12); color: #059669; }

        .cat-badge {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 0.74rem;
            font-weight: 600;
            background: rgba(14,165,233,0.10);
            color: var(--primary-color);
        }
        .empty-state {
            text-align: center;
            padding: 50px 20px;
            color: var(--text-muted);
        }
        .empty-state i { font-size: 2.5rem; opacity: 0.4; margin-bottom: 12px; display: block; }

        .flash-success {
            background: rgba(16,185,129,0.1);
            border-left: 4px solid var(--success-color, #10b981);
            border-radius: 8px;
            padding: 12px 16px;
            margin-bottom: 1.2rem;
            color: #065f46;
            font-size: 0.9rem;
        }
        .flash-error {
            background: rgba(239,68,68,0.1);
            border-left: 4px solid var(--danger-color, #ef4444);
            border-radius: 8px;
            padding: 12px 16px;
            margin-bottom: 1.2rem;
            color: #7f1d1d;
            font-size: 0.9rem;
        }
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
            <li><a href="cart"><i class="fa-solid fa-cart-shopping"></i> Report Cart</a></li>
            <c:choose>
                <c:when test="${sessionScope.user.tier == 'Pro' || sessionScope.user.role == 'Admin'}">
                    <li><a href="ForecastServlet"><i class="fa-solid fa-wand-magic-sparkles"></i> AI Forecast</a></li>
                    <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot</a></li>
                </c:when>
                <c:otherwise>
                    <li><a href="#" onclick="return false;" style="opacity:0.55;" title="Pro feature"><i class="fa-solid fa-lock" style="font-size:0.8em;"></i> AI Forecast</a></li>
                    <li><a href="chatbot.jsp"><i class="fa-solid fa-robot"></i> AI Chatbot <span style="font-size:0.68rem;background:rgba(245,158,11,0.15);color:#b45309;padding:1px 6px;border-radius:8px;margin-left:2px;">Free</span></a></li>
                </c:otherwise>
            </c:choose>
            <c:if test="${sessionScope.user.tier == 'Free'}">
                <li><a href="#" onclick="openUpgradeModal(); return false;" class="text-warning"><i class="fa-solid fa-crown"></i> Upgrade to Pro</a></li>
            </c:if>
            <li><a href="UserFeedbackServlet?action=list" class="active"><i class="fa-solid fa-comment-dots"></i> Feedback</a></li>
            <li><a href="profile.jsp"><i class="fa-solid fa-user"></i> Profile</a></li>
            <li><a href="AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
        </ul>
    </aside>

    <!-- Main Content -->
    <main class="main-content">
        <header class="page-header">
            <div>
                <h1><i class="fa-solid fa-comment-dots" style="color:var(--primary-color);"></i> Feedback</h1>
                <p class="text-muted">Gửi phản hồi, báo lỗi hoặc đề xuất tính năng cho chúng tôi</p>
            </div>
            <div class="user-profile">
                <span class="badge ${sessionScope.user.tier == 'Pro' ? 'badge-pro' : 'badge-free'}">
                    ${sessionScope.user.tier} Plan
                </span>
                <div class="avatar">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user.profileImage}">
                            <img src="${sessionScope.user.profileImage}" alt=""
                                 style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
                                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                            <span style="display:none;">${sessionScope.user.username.substring(0,1).toUpperCase()}</span>
                        </c:when>
                        <c:otherwise>
                            ${sessionScope.user.username.substring(0,1).toUpperCase()}
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </header>

        <div style="max-width: 860px;">

            <!-- Flash messages -->
            <c:if test="${not empty sessionScope.feedbackSuccess}">
                <div class="flash-success"><i class="fa-solid fa-circle-check"></i> ${sessionScope.feedbackSuccess}</div>
                <c:remove var="feedbackSuccess" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.feedbackError}">
                <div class="flash-error"><i class="fa-solid fa-circle-exclamation"></i> ${sessionScope.feedbackError}</div>
                <c:remove var="feedbackError" scope="session"/>
            </c:if>

            <!-- Submit Form -->
            <div class="feedback-form-card">
                <h2><i class="fa-solid fa-pen-to-square" style="color:var(--primary-color);"></i> Gửi Feedback Mới</h2>
                <form action="UserFeedbackServlet" method="POST">
                    <div class="form-grid">
                        <div class="form-group">
                            <label>Phân loại</label>
                            <select name="category" required>
                                <option value="Bug Report">🐛 Bug Report</option>
                                <option value="Feature Request">💡 Feature Request</option>
                                <option value="General" selected>💬 General</option>
                                <option value="Other">📌 Other</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Tiêu đề (Subject) *</label>
                            <input type="text" name="subject" placeholder="Mô tả ngắn gọn vấn đề / đề xuất..." required maxlength="200">
                        </div>
                    </div>
                    <div class="form-group" style="margin-bottom: 1rem;">
                        <label>Nội dung chi tiết *</label>
                        <textarea name="content" placeholder="Diễn đạt chi tiết: bạn gặp vấn đề gì, ở đâu, mong muốn gì..." required maxlength="3000"></textarea>
                    </div>
                    <div style="text-align: right;">
                        <button type="submit" class="btn btn-primary">
                            <i class="fa-solid fa-paper-plane"></i> Gửi Feedback
                        </button>
                    </div>
                </form>
            </div>

            <!-- My Feedback History -->
            <div class="card">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1.2rem;">
                    <h3 class="card-title" style="margin:0;">
                        <i class="fa-solid fa-clock-rotate-left" style="color:var(--text-muted);"></i>
                        Lịch sử Feedback của bạn
                        <span style="font-size:0.8rem; color:var(--text-muted); font-weight:400; margin-left:6px;">(${myFeedback.size()} mục)</span>
                    </h3>
                </div>

                <c:choose>
                    <c:when test="${empty myFeedback}">
                        <div class="empty-state">
                            <i class="fa-regular fa-comment"></i>
                            <p>Bạn chưa gửi feedback nào. Hãy chia sẻ với chúng tôi nhé!</p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="feedback-table">
                                <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>Phân loại</th>
                                        <th>Tiêu đề</th>
                                        <th>Trạng thái</th>
                                        <th>Ghi chú Admin</th>
                                        <th>Ngày gửi</th>
                                        <th>Xoá</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="fb" items="${myFeedback}">
                                        <tr>
                                            <td style="color:var(--text-muted); font-size:0.8rem;">#${fb.feedbackID}</td>
                                            <td><span class="cat-badge">${fb.category}</span></td>
                                            <td style="font-weight:500; max-width:220px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="${fb.subject}">${fb.subject}</td>
                                            <td>
                                                <span class="badge-status
                                                    <c:choose>
                                                        <c:when test="${fb.status == 'New'}">badge-new</c:when>
                                                        <c:when test="${fb.status == 'Read'}">badge-read</c:when>
                                                        <c:otherwise>badge-resolved</c:otherwise>
                                                    </c:choose>">
                                                    ${fb.status}
                                                </span>
                                            </td>
                                            <td style="font-size:0.85rem; color:var(--text-muted); font-style:italic; max-width:180px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;" title="${fb.adminNote}">
                                                <c:choose>
                                                    <c:when test="${not empty fb.adminNote}">${fb.adminNote}</c:when>
                                                    <c:otherwise>—</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td style="font-size:0.82rem; color:var(--text-muted);">${fb.createdAt}</td>
                                            <td>
                                                <a href="UserFeedbackServlet?action=delete&id=${fb.feedbackID}"
                                                   onclick="return confirm('Xoá feedback này?');"
                                                   style="color:var(--danger-color); font-size:0.85rem;">
                                                    <i class="fa-solid fa-trash"></i>
                                                </a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>

        </div>
    </main>
</div>
<jsp:include page="ai_chat_widget.jsp" />
</body>
</html>
