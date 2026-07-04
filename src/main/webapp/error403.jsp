<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <!DOCTYPE html>
    <html lang="vi">

    <head>
        <meta charset="UTF-8">
        <title>403 — Không có quyền</title>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
        <style>
            * {
                box-sizing: border-box;
                margin: 0;
                padding: 0;
            }

            body {
                font-family: 'Inter', sans-serif;
                background: #0d1117;
                color: #e6edf3;
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                text-align: center;
            }

            .card {
                background: #161b22;
                border: 1px solid #da3633;
                border-radius: 16px;
                padding: 48px 40px;
                max-width: 420px;
            }

            .icon {
                font-size: 3.5rem;
                margin-bottom: 16px;
            }

            h1 {
                font-size: 1.8rem;
                font-weight: 700;
                color: #ff7b72;
                margin-bottom: 12px;
            }

            p {
                color: #8b949e;
                font-size: 0.95rem;
                line-height: 1.6;
            }

            .btn {
                display: inline-block;
                margin-top: 24px;
                padding: 10px 24px;
                background: #238636;
                color: #fff;
                border-radius: 8px;
                text-decoration: none;
                font-weight: 600;
                font-size: 0.9rem;
            }

            .btn:hover {
                background: #2ea043;
            }
        </style>
    </head>

    <body>
        <div class="card">
            <div class="icon">🚫</div>
            <h1>403 — Bị từ chối</h1>
            <p>Bạn không có quyền truy cập trang này.<br>Chỉ Admin mới được phép vào khu vực này.</p>
            <a href="${pageContext.request.contextPath}/dashboard" class="btn">← Về Dashboard</a>
        </div>
    </body>

    </html>