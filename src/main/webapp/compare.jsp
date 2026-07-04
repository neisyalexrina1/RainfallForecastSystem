<%@page contentType="text/html" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>So Sánh Các Trạm - Rainfall Analytics</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        .station-chip { display:inline-flex; align-items:center; gap:0.4rem; padding:0.35rem 0.8rem; border-radius:999px; font-size:0.82rem; font-weight:600; background:var(--primary-color); color:#fff; cursor:pointer; transition:opacity 0.2s; }
        .station-chip.inactive { background:var(--border-color); color:var(--text-muted); }
        .station-chip .remove { font-size:0.9rem; opacity:0.7; cursor:pointer; }
        .stat-badge { display:inline-block; padding:0.2rem 0.55rem; border-radius:6px; font-size:0.78rem; font-weight:700; }
        .rank-gold   { color:#d97706; background:rgba(217,119,6,0.12); }
        .rank-silver { color:#6b7280; background:rgba(107,114,128,0.12); }
        .rank-bronze { color:#92400e; background:rgba(146,64,14,0.10); }
        .compare-table th, .compare-table td { padding:0.9rem 1rem; border-bottom:1px solid var(--border-color); font-size:0.9rem; }
        .compare-table th { font-weight:600; color:var(--text-muted); font-size:0.82rem; text-transform:uppercase; background:rgba(0,0,0,0.02); }
    </style>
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
            <li><a href="compare" class="active"><i class="fa-solid fa-code-compare"></i> Compare Stations</a></li>
            <li><a href="alerts"><i class="fa-solid fa-bell"></i> Alert Rules</a></li>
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
                <h1><i class="fa-solid fa-code-compare" style="color:var(--primary-color);"></i> So Sánh Các Trạm</h1>
                <p class="text-muted">Chọn nhiều trạm để so sánh lượng mưa với đầy đủ thống kê</p>
            </div>
        </header>

        <!-- Controls -->
        <div class="card mb-4">
            <div style="display:flex; flex-wrap:wrap; gap:1rem; align-items:flex-end;">
                <div>
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Thêm trạm</label>
                    <select id="stationPicker" class="form-control" style="width:200px;">
                        <option value="">-- Chọn trạm --</option>
                    </select>
                </div>
                <div>
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Chế độ xem</label>
                    <select id="viewType" class="form-control" style="width:150px;" onchange="loadData()">
                        <option value="monthly">Theo tháng</option>
                        <option value="yearly">Theo năm (5 năm)</option>
                    </select>
                </div>
                <div id="yearControl">
                    <label class="form-label" style="font-size:0.85rem; color:var(--text-muted); margin-bottom:0.4rem;">Năm</label>
                    <input type="number" id="yearInput" class="form-control" style="width:100px;" min="2010" max="2030" onchange="loadData()">
                </div>
                <div>
                    <button class="btn btn-primary" onclick="loadData()"><i class="fa-solid fa-rotate"></i> Cập nhật</button>
                    <button class="btn btn-outline" onclick="clearAll()" style="margin-left:0.4rem;" title="Bỏ chọn tất cả"><i class="fa-solid fa-xmark"></i> Xóa</button>
                </div>
            </div>
            <!-- Selected stations chips -->
            <div id="selectedChips" style="display:flex; flex-wrap:wrap; gap:0.5rem; margin-top:1rem;"></div>
        </div>

        <!-- Chart + Stats -->
        <div id="compareContent" style="display:none;">
            <!-- Line Chart -->
            <div class="card mb-4" style="min-width:0;">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:1rem;">
                    <h3 class="card-title" style="margin:0;" id="chartTitle">Biểu đồ so sánh lượng mưa</h3>
                    <span id="yearBadge" style="font-size:0.82rem; color:var(--text-muted);"></span>
                </div>
                <div style="position:relative; height:320px; width:100%;">
                    <canvas id="compareChart"></canvas>
                </div>
            </div>

            <!-- Stats Table -->
            <div class="card" style="overflow-x:auto;">
                <h3 class="card-title mb-4"><i class="fa-solid fa-table-columns"></i> Thống kê chi tiết</h3>
                <table class="compare-table" style="width:100%; border-collapse:collapse;">
                    <thead>
                        <tr>
                            <th>Trạm</th>
                            <th style="text-align:right;">Tổng (mm)</th>
                            <th style="text-align:right;">Trung bình (mm)</th>
                            <th style="text-align:right;">Cao nhất (mm)</th>
                            <th style="text-align:right;">Thấp nhất (mm)</th>
                            <th style="text-align:center;">Xếp hạng</th>
                        </tr>
                    </thead>
                    <tbody id="statsTableBody"></tbody>
                </table>
            </div>
        </div>

        <!-- Empty state -->
        <div id="emptyState" class="card" style="text-align:center; padding:4rem;">
            <i class="fa-solid fa-chart-column" style="font-size:3.5rem; opacity:0.2; margin-bottom:1.5rem; color:var(--primary-color);"></i>
            <h3 style="color:var(--text-muted); font-weight:500;">Chưa chọn trạm nào</h3>
            <p style="color:var(--text-muted); font-size:0.9rem;">Chọn ít nhất 2 trạm từ dropdown để bắt đầu so sánh</p>
        </div>
        <!-- Error state -->
        <div id="errorState" class="card" style="display:none; text-align:center; padding:3rem; border-left:4px solid #ef4444;">
            <i class="fa-solid fa-triangle-exclamation" style="font-size:2.5rem; color:#ef4444; margin-bottom:1rem;"></i>
            <h3 style="color:#ef4444; font-weight:500;" id="errorMsg">Lỗi tải dữ liệu</h3>
            <p style="color:var(--text-muted); font-size:0.88rem;">Kiểm tra console (F12) để xem chi tiết lỗi</p>
        </div>
        <!-- Loading state -->
        <div id="loadingState" class="card" style="display:none; text-align:center; padding:3rem;">
            <i class="fa-solid fa-spinner fa-spin" style="font-size:2.5rem; color:var(--primary-color); margin-bottom:1rem;"></i>
            <p style="color:var(--text-muted);">Đang tải dữ liệu...</p>
        </div>
    </main>
</div>

<script>
    // Context path injected by JSP — ensures correct fetch URLs regardless of deployment
    const CTX = '${pageContext.request.contextPath}';

    // ── State ─────────────────────────────────────────────────────────────────
    const STATION_COLORS = [
        '#0b6cb3','#10b981','#f59e0b','#ef4444','#8b5cf6',
        '#06b6d4','#f97316','#84cc16','#ec4899','#6366f1'
    ];
    let selectedStations = []; // [{id, name}]
    let allStations = [];
    let compareChart = null;

    // ── Init ──────────────────────────────────────────────────────────────────
    document.addEventListener('DOMContentLoaded', async () => {
        // Set default year
        document.getElementById('yearInput').value = new Date().getFullYear();

        // Load all stations from server
        try {
            const res = await fetch(CTX + '/api/stations');
            if (!res.ok) { console.error('Failed to load stations', res.status); return; }
            allStations = await res.json();
        } catch(e) { console.error('Fetch stations error', e); return; }

        const picker = document.getElementById('stationPicker');
        allStations.forEach(st => {
            const opt = document.createElement('option');
            opt.value = st.stationID;
            opt.textContent = st.stationName;
            picker.appendChild(opt);
        });

        picker.addEventListener('change', function() {
            const id   = parseInt(this.value);
            const name = this.options[this.selectedIndex].textContent;
            if (!id || selectedStations.find(s => s.id === id)) { this.value = ''; return; }
            selectedStations.push({id, name});
            this.value = '';
            renderChips();
            if (selectedStations.length >= 2) loadData();
        });
    });

    // ── Chips ─────────────────────────────────────────────────────────────────
    function renderChips() {
        const container = document.getElementById('selectedChips');
        container.innerHTML = '';
        selectedStations.forEach((st, idx) => {
            const color = STATION_COLORS[idx % STATION_COLORS.length];
            const chip = document.createElement('span');
            chip.className = 'station-chip';
            chip.style.background = color;
            chip.innerHTML = '<i class="fa-solid fa-broadcast-tower"></i>' + st.name + ' <span class="remove" onclick="removeStation(' + st.id + ')">\u00d7</span>';
            container.appendChild(chip);
        });
    }

    function removeStation(id) {
        selectedStations = selectedStations.filter(s => s.id !== id);
        renderChips();
        if (selectedStations.length >= 2) loadData();
        else { document.getElementById('compareContent').style.display='none'; document.getElementById('emptyState').style.display='block'; }
    }

    function clearAll() {
        selectedStations = [];
        renderChips();
        document.getElementById('compareContent').style.display = 'none';
        document.getElementById('emptyState').style.display = 'block';
    }

    // ── Load data via API ─────────────────────────────────────────────────────
    async function loadData() {
        if (selectedStations.length < 1) return;

        const ids   = selectedStations.map(s => s.id).join(',');
        const type  = document.getElementById('viewType').value;
        const year  = document.getElementById('yearInput').value;
        const yearly = (type === 'yearly');

        document.getElementById('yearControl').style.visibility = yearly ? 'hidden' : 'visible';

        // Show loading
        document.getElementById('emptyState').style.display  = 'none';
        document.getElementById('errorState').style.display  = 'none';
        document.getElementById('compareContent').style.display = 'none';
        document.getElementById('loadingState').style.display = 'block';

        let url = CTX + '/api/chart-data?stationIds=' + ids + '&type=' + type;
        if (!yearly) url += '&year=' + year;

        try {
            const res  = await fetch(url);
            if (!res.ok) {
                throw new Error(`Server trả về lỗi HTTP ${res.status}: ${res.statusText}`);
            }
            const data = await res.json();
            if (data.error) {
                throw new Error(data.error);
            }

            // Update year input to match what server used (auto-fallback)
            if (data.year && !yearly) {
                document.getElementById('yearInput').value = data.year;
            }

            document.getElementById('loadingState').style.display  = 'none';
            document.getElementById('compareContent').style.display = 'block';
            document.getElementById('chartTitle').textContent = yearly ? 'Xu h\u01b0\u1edbng l\u01b0\u1ee3ng m\u01b0a (5 n\u0103m)' : 'L\u01b0\u1ee3ng m\u01b0a h\u00e0ng th\u00e1ng \u2014 ' + data.year;
            document.getElementById('yearBadge').textContent  = yearly ? '' : 'N\u0103m ' + data.year;

            renderChart(data, yearly);
            renderStats(data.stats);
        } catch (err) {
            console.error('[CompareStations] loadData error:', err);
            document.getElementById('loadingState').style.display = 'none';
            document.getElementById('errorMsg').textContent = 'Lỗi: ' + err.message;
            document.getElementById('errorState').style.display = 'block';
        }
    }

    // ── Chart ─────────────────────────────────────────────────────────────────
    function renderChart(data, yearly) {
        if (compareChart) compareChart.destroy();
        const ctx = document.getElementById('compareChart').getContext('2d');

        // Semi-transparent versions of each color for bar chart fills
        var alphaColors = [
            'rgba(11,108,179,0.75)','rgba(16,185,129,0.75)','rgba(245,158,11,0.75)',
            'rgba(239,68,68,0.75)','rgba(139,92,246,0.75)','rgba(6,182,212,0.75)',
            'rgba(249,115,22,0.75)','rgba(132,204,22,0.75)','rgba(236,72,153,0.75)','rgba(99,102,241,0.75)'
        ];

        const datasets = data.datasets.map(function(ds, idx) {
            var color = STATION_COLORS[idx % STATION_COLORS.length];
            return {
                label: ds.stationName,
                data:  ds.data,
                borderColor: color,
                backgroundColor: yearly ? alphaColors[idx % alphaColors.length] : 'transparent',
                fill: false,
                tension: 0.4,
                borderWidth: 2.5,
                pointRadius: 5,
                pointHoverRadius: 8,
                pointBackgroundColor: color
            };
        });
        compareChart = new Chart(ctx, {
            type: yearly ? 'bar' : 'line',
            data: { labels: data.labels, datasets },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                interaction: { intersect: false, mode: 'index' },
                plugins: {
                    tooltip: {
                        backgroundColor: 'rgba(15,23,42,0.92)',
                        titleFont: { size: 13, family:'Inter' },
                        bodyFont: { size: 13, family:'Inter' },
                        padding: 12, cornerRadius: 8,
                        callbacks: {
                            label: function(c) { return ' ' + c.dataset.label + ': ' + c.formattedValue + ' mm'; }
                        }
                    },
                    legend: { labels: { font: { family:'Inter', size:12 }, usePointStyle: true } }
                },
                scales: {
                    y: { grid: { color:'rgba(0,0,0,0.04)' }, ticks: { callback: v => v + ' mm' } },
                    x: { grid: { display:false } }
                }
            }
        });
    }

    // ── Stats Table ───────────────────────────────────────────────────────────
    function renderStats(stats) {
        if (!stats || stats.length === 0) return;
        // Sort by total descending to rank
        const sorted = [...stats].sort((a, b) => b.total - a.total);
        const rankClass = ['rank-gold','rank-silver','rank-bronze'];
        const rankLabel = ['🥇 1st','🥈 2nd','🥉 3rd'];

        const tbody = document.getElementById('statsTableBody');
        tbody.innerHTML = '';
        stats.forEach(st => {
            const rank = sorted.findIndex(s => s.stationId === st.stationId);
            const rkClass = rank < 3 ? rankClass[rank] : '';
            const rkLabel = rank < 3 ? rankLabel[rank] : '#' + (rank + 1);
            var color = STATION_COLORS[stats.indexOf(st) % STATION_COLORS.length];
            tbody.innerHTML += '<tr>' +
                '<td style="font-weight:600;"><i class="fa-solid fa-broadcast-tower" style="color:' + color + ';margin-right:0.4rem;"></i>' + st.stationName + '</td>' +
                '<td style="text-align:right; font-weight:700;">' + st.total.toFixed(1) + '</td>' +
                '<td style="text-align:right;">' + st.avg.toFixed(1) + '</td>' +
                '<td style="text-align:right; color:#0b6cb3; font-weight:600;">' + st.max.toFixed(1) + '</td>' +
                '<td style="text-align:right; color:#94a3b8;">' + st.min.toFixed(1) + '</td>' +
                '<td style="text-align:center;"><span class="stat-badge ' + rkClass + '">' + rkLabel + '</span></td>' +
            '</tr>';
        });
    }
</script>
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

