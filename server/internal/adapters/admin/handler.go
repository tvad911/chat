package admin

import (
	"encoding/json"
	"html/template"
	"net/http"
	"runtime"
	"time"

	"goshield-server/pkg/logger"
)

// Handler serves the admin dashboard and REST API endpoints.
type Handler struct {
	log       *logger.Logger
	startTime time.Time
	tmpl      *template.Template
}

// NewHandler creates a new admin Handler.
func NewHandler(log *logger.Logger) *Handler {
	h := &Handler{
		log:       log,
		startTime: time.Now(),
	}
	h.tmpl = template.Must(template.New("dashboard").Parse(dashboardHTML))
	return h
}

// RegisterRoutes registers all admin routes on the given mux.
func (h *Handler) RegisterRoutes(mux *http.ServeMux) {
	// Dashboard UI
	mux.HandleFunc("/admin", h.handleDashboard)
	mux.HandleFunc("/admin/", h.handleDashboard)

	// REST API
	mux.HandleFunc("/api/admin/stats", h.handleStats)
	mux.HandleFunc("/api/admin/health", h.handleHealth)

	// Static assets
	mux.HandleFunc("/admin/styles.css", h.handleCSS)
}

// ServerStats holds real-time server statistics.
type ServerStats struct {
	Uptime         string `json:"uptime"`
	GoVersion      string `json:"go_version"`
	NumGoroutines  int    `json:"num_goroutines"`
	NumCPU         int    `json:"num_cpu"`
	MemAllocMB     float64 `json:"mem_alloc_mb"`
	MemSysMB       float64 `json:"mem_sys_mb"`
	GCCycles       uint32 `json:"gc_cycles"`
	OnlineUsers    int    `json:"online_users"`
	TotalUsers     int    `json:"total_users"`
	TotalGroups    int    `json:"total_groups"`
	MessagesQueued int    `json:"messages_queued"`
}

func (h *Handler) handleDashboard(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	h.tmpl.Execute(w, nil)
}

func (h *Handler) handleStats(w http.ResponseWriter, r *http.Request) {
	var m runtime.MemStats
	runtime.ReadMemStats(&m)

	stats := ServerStats{
		Uptime:        time.Since(h.startTime).Round(time.Second).String(),
		GoVersion:     runtime.Version(),
		NumGoroutines: runtime.NumGoroutine(),
		NumCPU:        runtime.NumCPU(),
		MemAllocMB:    float64(m.Alloc) / 1024 / 1024,
		MemSysMB:      float64(m.Sys) / 1024 / 1024,
		GCCycles:      m.NumGC,
		// TODO: Wire to actual repositories for real counts
		OnlineUsers:    0,
		TotalUsers:     0,
		TotalGroups:    0,
		MessagesQueued: 0,
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(stats)
}

func (h *Handler) handleHealth(w http.ResponseWriter, r *http.Request) {
	health := map[string]interface{}{
		"status":    "ok",
		"timestamp": time.Now().UTC().Format(time.RFC3339),
		"services": map[string]string{
			"grpc":      "running",
			"websocket": "running",
			// TODO: Check actual DB connections
			"postgres": "unknown",
			"scylla":   "unknown",
			"redis":    "unknown",
			"minio":    "unknown",
		},
	}

	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(health)
}

func (h *Handler) handleCSS(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/css")
	w.Write([]byte(dashboardCSS))
}
