<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:if test="${empty sessionScope.user || sessionScope.user.role != 'Admin'}">
    <% response.sendRedirect("index.jsp"); %>
</c:if>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Profile - Rainfall Analytics</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <style>
        .profile-header {
            background: linear-gradient(135deg, var(--danger-color) 0%, #7f1d1d 100%);
            color: white;
            padding: 3rem 2rem;
            border-radius: var(--border-radius);
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 2rem;
        }

        .profile-avatar-large {
            width: 100px;
            height: 100px;
            background-color: rgba(255, 255, 255, 0.2);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            font-weight: 700;
            border-radius: 50%;
            border: 4px solid rgba(255, 255, 255, 0.5);
            position: relative;
        }

        .profile-avatar-large img {
            width: 100%;
            height: 100%;
            border-radius: 50%;
            object-fit: cover;
        }

        .avatar-camera-btn {
            position: absolute;
            bottom: -2px;
            right: -2px;
            width: 32px;
            height: 32px;
            background: #fff;
            border: 2px solid var(--danger-color);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: var(--danger-color);
            font-size: 0.85rem;
            transition: all 0.2s;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.15);
        }

        .avatar-camera-btn:hover {
            background: var(--danger-color);
            color: #fff;
            transform: scale(1.1);
        }

        .profile-info h2 {
            color: white;
            margin-bottom: 0.25rem;
            font-size: 2rem;
        }

        .profile-detail-row {
            display: flex;
            padding: 1rem 0;
            border-bottom: 1px solid var(--border-color);
        }

        .profile-detail-row:last-child {
            border-bottom: none;
        }

        .profile-detail-label {
            width: 150px;
            font-weight: 600;
            color: var(--text-muted);
        }
    </style>
</head>

<body class="admin-theme">
    <div class="dashboard-container">
        <!-- Admin Sidebar (Replicated from admin.jsp) -->
        <aside class="sidebar">
            <div class="sidebar-header">
                <a href="index.jsp" class="logo">
                    <i class="fa-solid fa-lock"></i> Admin Panel
                </a>
            </div>
            <ul class="sidebar-menu">
                <li><a href="AdminServlet?action=dashboard" class="${adminPage == 'dashboard' ? 'active' : ''}">
                    <i class="fa-solid fa-chart-line"></i> Dashboard</a></li>
                <li><a href="AdminServlet?action=manageStations" class="${adminPage == 'manageStations' ? 'active' : ''}">
                    <i class="fa-solid fa-map-location-dot"></i> Manage Stations</a></li>
                <li><a href="AdminServlet?action=rainfallData" class="${adminPage == 'rainfallData' ? 'active' : ''}">
                    <i class="fa-solid fa-database"></i> Rainfall Data</a></li>
                <li><a href="AdminServlet?action=forecastLogs" class="${adminPage == 'forecastLogs' ? 'active' : ''}">
                    <i class="fa-solid fa-list"></i> Forecast Logs</a></li>
                <li><a href="AdminServlet?action=manageUsers" class="${adminPage == 'manageUsers' ? 'active' : ''}">
                    <i class="fa-solid fa-users"></i> User Management</a></li>
                <li><a href="AdminServlet?action=manageOrders" class="${adminPage == 'manageOrders' ? 'active' : ''}">
                    <i class="fa-solid fa-receipt"></i> Orders</a></li>
                <li><a href="${pageContext.request.contextPath}/admin/requests" class="${pageContext.request.servletPath == '/admin_requests.jsp' ? 'active' : ''}">
                    <i class="fa-solid fa-list-check"></i> Admin Requests</a></li>
                <li><a href="AdminServlet?action=feedback" class="${adminPage == 'feedback' ? 'active' : ''}">
                    <i class="fa-solid fa-comment-dots"></i> User Feedback</a></li>
                <li><a href="AdminServlet?action=profile" class="${adminPage == 'profile' || adminPage == null ? 'active' : ''}">
                    <i class="fa-solid fa-user"></i> Profile</a></li>
                <li><a href="AuthServlet?action=logout">
                    <i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
            </ul>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <header class="page-header">
                <div>
                    <h1>Admin Profile</h1>
                    <p class="text-muted">Quản lý thông tin quản trị viên</p>
                </div>
                <div class="user-profile">
                    <span class="badge" style="background-color: var(--danger-color); color: white;">ADMIN</span>
                    <c:choose>
                        <c:when test="${not empty sessionScope.user.profileImage}">
                            <div class="avatar" style="background-image: url('${sessionScope.user.profileImage}'); background-size: cover; background-position: center;"></div>
                        </c:when>
                        <c:otherwise>
                            <div class="avatar" style="background-color: var(--danger-color);">${sessionScope.user.username.substring(0,1).toUpperCase()}</div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </header>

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

            <div class="profile-header">
                <div class="profile-avatar-large">
                    <c:choose>
                        <c:when test="${not empty sessionScope.user.profileImage}">
                            <img src="${sessionScope.user.profileImage}" alt="Admin Avatar" id="headerAvatarImg">
                        </c:when>
                        <c:otherwise>
                            <span>${sessionScope.user.username.substring(0,1).toUpperCase()}</span>
                        </c:otherwise>
                    </c:choose>
                    <label for="avatarUpload" class="avatar-camera-btn" title="Thay đổi Avatar">
                        <i class="fa-solid fa-camera"></i>
                    </label>
                </div>
                
                <div class="profile-info">
                    <h2>${not empty sessionScope.user.fullName ? sessionScope.user.fullName : sessionScope.user.username}</h2>
                    <p><i class="fa-solid fa-shield-halved"></i> System Administrator</p>
                </div>
            </div>

            <!-- Avatar Upload Form (Hidden) -->
            <form id="avatarForm" action="ProfileServlet" method="POST" enctype="multipart/form-data" style="display: none;">
                <input type="hidden" name="action" value="updateAvatar">
                <input type="hidden" name="redirect" value="AdminServlet?action=profile">
                <input type="file" id="avatarUpload" name="avatarFile" accept="image/png, image/jpeg, image/webp" onchange="document.getElementById('avatarForm').submit()">
            </form>

            <div class="grid-2">
                <!-- Profile Information Form -->
                <div class="card">
                    <h3 class="card-title"><i class="fa-regular fa-id-card"></i> Thông Tin Hệ Thống</h3>
                    
                    <form action="ProfileServlet" method="POST" class="mt-4">
                        <input type="hidden" name="action" value="updateProfile">
                        <input type="hidden" name="redirect" value="AdminServlet?action=profile">
                        
                        <div class="form-group">
                            <label class="form-label">Tên Đăng Nhập</label>
                            <input type="text" class="form-control" value="${sessionScope.user.username}" readonly style="background-color: var(--bg-color); cursor: not-allowed;">
                        </div>
                        
                        <div class="form-group">
                            <label for="fullName" class="form-label">Họ Tên Quản Trị Viên</label>
                            <input type="text" id="fullName" name="fullName" class="form-control" value="${sessionScope.user.fullName}" placeholder="Nhập họ tên...">
                        </div>
                        
                        <div class="form-group">
                            <label for="email" class="form-label">Email Hệ Thống</label>
                            <input type="email" id="email" name="email" class="form-control" value="${sessionScope.user.email}" placeholder="admin@domain.com">
                        </div>
                        
                        <div class="form-group">
                            <label for="phone" class="form-label">Số Điện Thoại</label>
                            <input type="tel" id="phone" name="phone" class="form-control" value="${sessionScope.user.phone}" placeholder="Nhập số điện thoại...">
                        </div>
                        
                        <button type="submit" class="btn btn-primary mt-2"><i class="fa-solid fa-floppy-disk"></i> Lưu Thay Đổi</button>
                    </form>
                </div>

                <!-- Password Change Form -->
                <div class="card">
                    <h3 class="card-title"><i class="fa-solid fa-key"></i> Đổi Mật Khẩu Admin</h3>
                    
                    <form action="ProfileServlet" method="POST" class="mt-4">
                        <input type="hidden" name="action" value="changePassword">
                        <input type="hidden" name="redirect" value="AdminServlet?action=profile">
                        
                        <div class="form-group">
                            <label for="currentPassword" class="form-label">Mật khẩu hiện tại</label>
                            <input type="password" id="currentPassword" name="currentPassword" class="form-control" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="newPassword" class="form-label">Mật khẩu mới</label>
                            <input type="password" id="newPassword" name="newPassword" class="form-control" required minlength="6">
                            <small class="text-muted mt-1" style="display:block;">Tối thiểu 6 ký tự</small>
                        </div>
                        
                        <div class="form-group">
                            <label for="confirmPassword" class="form-label">Xác nhận mật khẩu mới</label>
                            <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required minlength="6">
                        </div>
                        
                        <button type="submit" class="btn" style="background-color: var(--danger-color); color: white; margin-top: 0.5rem;">
                            <i class="fa-solid fa-shield-cat"></i> Cập Nhật Mật Khẩu
                        </button>
                    </form>
                </div>
            </div>
            
            <!-- Read-only Admin Stats -->
            <div class="card mt-4">
                <h3 class="card-title"><i class="fa-solid fa-server"></i> Server Overview</h3>
                <div class="mt-2 text-muted" style="line-height:2;">
                    <div><strong>Vai trò:</strong> Quản trị viên cấp cao (Full Access)</div>
                    <div><strong>Lần đăng nhập cuối:</strong> ${sessionScope.user.lastLoginAt}</div>
                    <div><strong>Trạng thái hệ thống:</strong> Đang hoạt động ổn định</div>
                </div>
            </div>

        </main>
    </div>
</body>
</html>
