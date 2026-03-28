package admin

// dashboardHTML is the embedded HTML template for the admin dashboard.
const dashboardHTML = `<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>GoShield Chat — Admin Dashboard</title>
    <link rel="stylesheet" href="/admin/styles.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
    <div class="app">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="logo">
                <div class="logo-icon">🛡</div>
                <span class="logo-text">GoShield</span>
            </div>
            <nav class="nav">
                <a href="#" class="nav-item active" data-section="overview">
                    <span class="nav-icon">📊</span> Overview
                </a>
                <a href="#" class="nav-item" data-section="users">
                    <span class="nav-icon">👥</span> Users
                </a>
                <a href="#" class="nav-item" data-section="groups">
                    <span class="nav-icon">💬</span> Groups
                </a>
                <a href="#" class="nav-item" data-section="services">
                    <span class="nav-icon">⚙️</span> Services
                </a>
                <a href="#" class="nav-item" data-section="logs">
                    <span class="nav-icon">📋</span> Logs
                </a>
            </nav>
            <div class="sidebar-footer">
                <div class="version">v0.1.0-dev</div>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main">
            <header class="header">
                <h1 class="page-title">Dashboard</h1>
                <div class="header-actions">
                    <span class="status-badge online" id="server-status">● Online</span>
                    <span class="header-time" id="current-time"></span>
                </div>
            </header>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon users-icon">👥</div>
                    <div class="stat-info">
                        <span class="stat-value" id="online-users">0</span>
                        <span class="stat-label">Online Users</span>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon total-icon">📇</div>
                    <div class="stat-info">
                        <span class="stat-value" id="total-users">0</span>
                        <span class="stat-label">Total Users</span>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon groups-icon">💬</div>
                    <div class="stat-info">
                        <span class="stat-value" id="total-groups">0</span>
                        <span class="stat-label">Groups</span>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon queue-icon">📨</div>
                    <div class="stat-info">
                        <span class="stat-value" id="messages-queued">0</span>
                        <span class="stat-label">Queued Messages</span>
                    </div>
                </div>
            </div>

            <!-- Server Info + Health -->
            <div class="panels-grid">
                <!-- Runtime Panel -->
                <div class="panel">
                    <div class="panel-header">
                        <h2>Server Runtime</h2>
                        <span class="refresh-btn" onclick="fetchStats()">🔄</span>
                    </div>
                    <div class="panel-body">
                        <table class="info-table">
                            <tr><td class="label">Uptime</td><td id="uptime">—</td></tr>
                            <tr><td class="label">Go Version</td><td id="go-version">—</td></tr>
                            <tr><td class="label">Goroutines</td><td id="goroutines">—</td></tr>
                            <tr><td class="label">CPUs</td><td id="num-cpu">—</td></tr>
                            <tr><td class="label">Memory (Alloc)</td><td id="mem-alloc">—</td></tr>
                            <tr><td class="label">Memory (Sys)</td><td id="mem-sys">—</td></tr>
                            <tr><td class="label">GC Cycles</td><td id="gc-cycles">—</td></tr>
                        </table>
                    </div>
                </div>

                <!-- Health Panel -->
                <div class="panel">
                    <div class="panel-header">
                        <h2>Service Health</h2>
                        <span class="refresh-btn" onclick="fetchHealth()">🔄</span>
                    </div>
                    <div class="panel-body">
                        <div class="health-grid" id="health-grid">
                            <div class="health-item">
                                <span class="health-dot unknown"></span>
                                <span>Loading...</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Endpoints Info -->
            <div class="panel">
                <div class="panel-header">
                    <h2>API Endpoints</h2>
                </div>
                <div class="panel-body">
                    <table class="endpoints-table">
                        <thead>
                            <tr>
                                <th>Protocol</th>
                                <th>Endpoint</th>
                                <th>Description</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td><span class="badge grpc">gRPC</span></td>
                                <td><code>:50051</code></td>
                                <td>Auth, PreKey, User, Group, File services</td>
                                <td><span class="status-dot green"></span></td>
                            </tr>
                            <tr>
                                <td><span class="badge ws">WebSocket</span></td>
                                <td><code>/ws</code></td>
                                <td>Real-time messaging (E2EE)</td>
                                <td><span class="status-dot green"></span></td>
                            </tr>
                            <tr>
                                <td><span class="badge rest">REST</span></td>
                                <td><code>/api/admin/stats</code></td>
                                <td>Server runtime statistics (JSON)</td>
                                <td><span class="status-dot green"></span></td>
                            </tr>
                            <tr>
                                <td><span class="badge rest">REST</span></td>
                                <td><code>/api/admin/health</code></td>
                                <td>Service health checks (JSON)</td>
                                <td><span class="status-dot green"></span></td>
                            </tr>
                            <tr>
                                <td><span class="badge rest">REST</span></td>
                                <td><code>/health</code></td>
                                <td>Simple health probe</td>
                                <td><span class="status-dot green"></span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>

    <script>
        // Auto-refresh stats every 5 seconds
        async function fetchStats() {
            try {
                const res = await fetch('/api/admin/stats');
                const data = await res.json();

                document.getElementById('online-users').textContent = data.online_users;
                document.getElementById('total-users').textContent = data.total_users;
                document.getElementById('total-groups').textContent = data.total_groups;
                document.getElementById('messages-queued').textContent = data.messages_queued;
                document.getElementById('uptime').textContent = data.uptime;
                document.getElementById('go-version').textContent = data.go_version;
                document.getElementById('goroutines').textContent = data.num_goroutines;
                document.getElementById('num-cpu').textContent = data.num_cpu;
                document.getElementById('mem-alloc').textContent = data.mem_alloc_mb.toFixed(2) + ' MB';
                document.getElementById('mem-sys').textContent = data.mem_sys_mb.toFixed(2) + ' MB';
                document.getElementById('gc-cycles').textContent = data.gc_cycles;
            } catch (e) {
                document.getElementById('server-status').className = 'status-badge offline';
                document.getElementById('server-status').textContent = '● Offline';
            }
        }

        async function fetchHealth() {
            try {
                const res = await fetch('/api/admin/health');
                const data = await res.json();
                const grid = document.getElementById('health-grid');
                grid.innerHTML = '';

                for (const [service, status] of Object.entries(data.services)) {
                    const item = document.createElement('div');
                    item.className = 'health-item';

                    const dot = document.createElement('span');
                    dot.className = 'health-dot ' + (status === 'running' ? 'green' : status === 'unknown' ? 'yellow' : 'red');

                    const label = document.createElement('span');
                    label.textContent = service.charAt(0).toUpperCase() + service.slice(1);

                    const statusLabel = document.createElement('span');
                    statusLabel.className = 'health-status';
                    statusLabel.textContent = status;

                    item.appendChild(dot);
                    item.appendChild(label);
                    item.appendChild(statusLabel);
                    grid.appendChild(item);
                }
            } catch (e) {
                console.error('Health check failed:', e);
            }
        }

        function updateTime() {
            const now = new Date();
            document.getElementById('current-time').textContent = now.toLocaleString('vi-VN');
        }

        // Nav click handler
        document.querySelectorAll('.nav-item').forEach(item => {
            item.addEventListener('click', (e) => {
                e.preventDefault();
                document.querySelectorAll('.nav-item').forEach(i => i.classList.remove('active'));
                item.classList.add('active');
            });
        });

        // Init
        fetchStats();
        fetchHealth();
        updateTime();
        setInterval(fetchStats, 5000);
        setInterval(fetchHealth, 30000);
        setInterval(updateTime, 1000);
    </script>
</body>
</html>`
