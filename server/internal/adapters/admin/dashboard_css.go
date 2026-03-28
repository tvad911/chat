package admin

// dashboardCSS is the embedded CSS for the admin dashboard.
const dashboardCSS = `
/* ─── Reset & Base ─────────────────────────────── */
*, *::before, *::after {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

:root {
    --bg-primary: #0f0f23;
    --bg-secondary: #1a1a3e;
    --bg-card: #1e1e42;
    --bg-hover: #2a2a5a;
    --text-primary: #e4e4f0;
    --text-secondary: #9999bb;
    --text-muted: #6666aa;
    --accent: #6c63ff;
    --accent-glow: rgba(108, 99, 255, 0.3);
    --green: #4ade80;
    --yellow: #fbbf24;
    --red: #f87171;
    --blue: #60a5fa;
    --border: rgba(108, 99, 255, 0.15);
    --radius: 12px;
    --radius-sm: 8px;
    --shadow: 0 4px 24px rgba(0, 0, 0, 0.3);
}

body {
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
    background: var(--bg-primary);
    color: var(--text-primary);
    line-height: 1.6;
    min-height: 100vh;
}

/* ─── Layout ───────────────────────────────────── */
.app {
    display: flex;
    min-height: 100vh;
}

/* ─── Sidebar ──────────────────────────────────── */
.sidebar {
    width: 240px;
    background: var(--bg-secondary);
    border-right: 1px solid var(--border);
    display: flex;
    flex-direction: column;
    padding: 24px 16px;
    position: fixed;
    top: 0;
    left: 0;
    height: 100vh;
    z-index: 10;
}

.logo {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 8px 24px;
    border-bottom: 1px solid var(--border);
    margin-bottom: 24px;
}

.logo-icon {
    font-size: 28px;
    width: 44px;
    height: 44px;
    background: linear-gradient(135deg, var(--accent), #8b5cf6);
    border-radius: var(--radius-sm);
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 0 20px var(--accent-glow);
}

.logo-text {
    font-size: 20px;
    font-weight: 700;
    background: linear-gradient(135deg, var(--accent), #a78bfa);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
}

.nav {
    display: flex;
    flex-direction: column;
    gap: 4px;
    flex: 1;
}

.nav-item {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 12px;
    border-radius: var(--radius-sm);
    color: var(--text-secondary);
    text-decoration: none;
    font-size: 14px;
    font-weight: 500;
    transition: all 0.2s ease;
}

.nav-item:hover {
    background: var(--bg-hover);
    color: var(--text-primary);
}

.nav-item.active {
    background: linear-gradient(135deg, rgba(108, 99, 255, 0.2), rgba(139, 92, 246, 0.15));
    color: var(--accent);
    border: 1px solid var(--border);
}

.nav-icon {
    font-size: 18px;
    width: 24px;
    text-align: center;
}

.sidebar-footer {
    padding-top: 16px;
    border-top: 1px solid var(--border);
}

.version {
    font-size: 12px;
    color: var(--text-muted);
    text-align: center;
}

/* ─── Main Content ─────────────────────────────── */
.main {
    flex: 1;
    margin-left: 240px;
    padding: 24px 32px;
    min-height: 100vh;
}

.header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 32px;
}

.page-title {
    font-size: 28px;
    font-weight: 700;
    background: linear-gradient(135deg, var(--text-primary), var(--accent));
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
}

.header-actions {
    display: flex;
    align-items: center;
    gap: 16px;
}

.status-badge {
    padding: 6px 14px;
    border-radius: 20px;
    font-size: 13px;
    font-weight: 600;
}

.status-badge.online {
    background: rgba(74, 222, 128, 0.15);
    color: var(--green);
    border: 1px solid rgba(74, 222, 128, 0.3);
}

.status-badge.offline {
    background: rgba(248, 113, 113, 0.15);
    color: var(--red);
    border: 1px solid rgba(248, 113, 113, 0.3);
}

.header-time {
    font-size: 13px;
    color: var(--text-secondary);
    font-variant-numeric: tabular-nums;
}

/* ─── Stats Cards ──────────────────────────────── */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 20px;
    margin-bottom: 28px;
}

.stat-card {
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    padding: 20px 24px;
    display: flex;
    align-items: center;
    gap: 16px;
    transition: all 0.3s ease;
    box-shadow: var(--shadow);
}

.stat-card:hover {
    transform: translateY(-2px);
    border-color: var(--accent);
    box-shadow: 0 8px 32px rgba(108, 99, 255, 0.15);
}

.stat-icon {
    font-size: 32px;
    width: 56px;
    height: 56px;
    border-radius: var(--radius-sm);
    display: flex;
    align-items: center;
    justify-content: center;
}

.users-icon { background: rgba(108, 99, 255, 0.15); }
.total-icon { background: rgba(96, 165, 250, 0.15); }
.groups-icon { background: rgba(74, 222, 128, 0.15); }
.queue-icon { background: rgba(251, 191, 36, 0.15); }

.stat-info {
    display: flex;
    flex-direction: column;
}

.stat-value {
    font-size: 28px;
    font-weight: 700;
    line-height: 1.2;
    font-variant-numeric: tabular-nums;
}

.stat-label {
    font-size: 13px;
    color: var(--text-secondary);
    font-weight: 500;
}

/* ─── Panels ───────────────────────────────────── */
.panels-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
    gap: 20px;
    margin-bottom: 28px;
}

.panel {
    background: var(--bg-card);
    border: 1px solid var(--border);
    border-radius: var(--radius);
    box-shadow: var(--shadow);
    overflow: hidden;
    margin-bottom: 20px;
}

.panel-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 16px 24px;
    border-bottom: 1px solid var(--border);
}

.panel-header h2 {
    font-size: 16px;
    font-weight: 600;
}

.refresh-btn {
    cursor: pointer;
    font-size: 16px;
    opacity: 0.6;
    transition: all 0.2s;
}

.refresh-btn:hover {
    opacity: 1;
    transform: rotate(180deg);
}

.panel-body {
    padding: 20px 24px;
}

/* ─── Info Table ───────────────────────────────── */
.info-table {
    width: 100%;
    border-collapse: collapse;
}

.info-table tr {
    border-bottom: 1px solid rgba(108, 99, 255, 0.08);
}

.info-table tr:last-child {
    border-bottom: none;
}

.info-table td {
    padding: 10px 0;
    font-size: 14px;
}

.info-table .label {
    color: var(--text-secondary);
    width: 140px;
    font-weight: 500;
}

/* ─── Health Grid ──────────────────────────────── */
.health-grid {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.health-item {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 10px 14px;
    background: var(--bg-secondary);
    border-radius: var(--radius-sm);
    font-size: 14px;
}

.health-dot {
    width: 10px;
    height: 10px;
    border-radius: 50%;
    flex-shrink: 0;
}

.health-dot.green { background: var(--green); box-shadow: 0 0 8px rgba(74, 222, 128, 0.5); }
.health-dot.yellow { background: var(--yellow); box-shadow: 0 0 8px rgba(251, 191, 36, 0.5); }
.health-dot.red { background: var(--red); box-shadow: 0 0 8px rgba(248, 113, 113, 0.5); }
.health-dot.unknown { background: var(--text-muted); }

.health-status {
    margin-left: auto;
    font-size: 12px;
    color: var(--text-muted);
    text-transform: uppercase;
    font-weight: 600;
    letter-spacing: 0.5px;
}

/* ─── Endpoints Table ──────────────────────────── */
.endpoints-table {
    width: 100%;
    border-collapse: collapse;
}

.endpoints-table thead th {
    text-align: left;
    padding: 12px 16px;
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    color: var(--text-muted);
    border-bottom: 1px solid var(--border);
}

.endpoints-table tbody td {
    padding: 14px 16px;
    font-size: 14px;
    border-bottom: 1px solid rgba(108, 99, 255, 0.06);
}

.endpoints-table tbody tr:last-child td {
    border-bottom: none;
}

.endpoints-table code {
    background: var(--bg-secondary);
    padding: 3px 8px;
    border-radius: 4px;
    font-size: 13px;
    color: var(--accent);
    font-family: 'SF Mono', 'Cascadia Code', 'Fira Code', monospace;
}

/* ─── Badges ───────────────────────────────────── */
.badge {
    display: inline-block;
    padding: 3px 10px;
    border-radius: 4px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
}

.badge.grpc {
    background: rgba(108, 99, 255, 0.2);
    color: var(--accent);
}

.badge.ws {
    background: rgba(74, 222, 128, 0.2);
    color: var(--green);
}

.badge.rest {
    background: rgba(96, 165, 250, 0.2);
    color: var(--blue);
}

.status-dot {
    display: inline-block;
    width: 8px;
    height: 8px;
    border-radius: 50%;
}

.status-dot.green {
    background: var(--green);
    box-shadow: 0 0 6px rgba(74, 222, 128, 0.5);
}

/* ─── Responsive ───────────────────────────────── */
@media (max-width: 768px) {
    .sidebar {
        width: 64px;
        padding: 16px 8px;
    }
    .logo-text, .nav-item span:not(.nav-icon), .version { display: none; }
    .main { margin-left: 64px; padding: 16px; }
    .panels-grid { grid-template-columns: 1fr; }
    .stats-grid { grid-template-columns: repeat(2, 1fr); }
}
`
