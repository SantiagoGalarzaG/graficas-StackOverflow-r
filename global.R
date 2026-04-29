# global.R — constantes compartidas, carga de datos y helpers
library(shiny)
library(plotly)
library(jsonlite)
library(dplyr)
library(tidyr)

# ── Ruta de datos ──────────────────────────────────────────────────────────────
DATA_DIR <- normalizePath(file.path(getwd(), "..", "js_d3", "data"), mustWork = FALSE)

load_chart <- function(name) {
  fromJSON(file.path(DATA_DIR, paste0(name, ".json")), simplifyVector = FALSE)
}

# ── Paleta ─────────────────────────────────────────────────────────────────────
BG      <- "#0d1117"; SURFACE <- "#161b22"; SURF2 <- "#1c2128"
BORDER  <- "#30363d"; ACCENT  <- "#58a6ff"; ACCENT2 <- "#f78166"
ACCENT3 <- "#3fb950"; ACCENT4 <- "#d2a8ff"; TEXT  <- "#e6edf3"; MUTED <- "#8b949e"

ROLE_COLORS <- c(
  "Full-stack"         = "#58a6ff", "Back-end"           = "#3fb950",
  "Front-end"          = "#f78166", "Mobile"             = "#d2a8ff",
  "Data/ML"            = "#ffa657", "DevOps"             = "#79c0ff",
  "Architect"          = "#56d364", "Data Engineer"      = "#ffb3c1",
  "Student"            = "#8b949e", "Desktop/Enterprise" = "#e3b341"
)

REGION_COLORS <- c(
  "América del Norte"        = "#58a6ff", "Europa Occidental"        = "#3fb950",
  "Asia Oriental y Pacífico" = "#d2a8ff", "Medio Oriente"            = "#ffa657",
  "Europa del Este"          = "#79c0ff", "Asia del Sur"             = "#56d364",
  "América Latina"           = "#f78166", "África Subsahariana"      = "#ff7b72"
)

TRUST_COLORS <- c(
  "Highly trust"      = "#3fb950", "Somewhat trust"    = "#79c0ff",
  "Neither"           = "#8b949e", "Somewhat distrust" = "#ffa657",
  "Highly distrust"   = "#f85149"
)

SENT_COLORS <- c(
  "Very favorable"   = "#3fb950", "Favorable"        = "#79c0ff",
  "Indifferent"      = "#8b949e", "Unfavorable"      = "#ffa657",
  "Very unfavorable" = "#f85149"
)

EXP_ES <- c(
  "Junior (0-4 yrs)"   = "Junior (0–4 años)",
  "Mid (5-9 yrs)"      = "Mid (5–9 años)",
  "Senior (10-19 yrs)" = "Senior (10–19 años)",
  "Expert (20+ yrs)"   = "Expert (20+ años)"
)

AI_ES <- c(
  "No — won't use" = "No, no la usará",
  "No — plan soon" = "No, pero planea",
  "Monthly/rarely"      = "Mensual/raramente",
  "Weekly"              = "Semanalmente",
  "Daily"               = "Diariamente"
)

ED_ES <- c(
  "Primary school"       = "Escuela primaria",
  "Secondary school"     = "Educación secundaria",
  "Some college"         = "Universidad (sin título)",
  "Associate degree"     = "Grado asociado",
  "Bachelor's degree"    = "Licenciatura",
  "Master's degree"      = "Maestría",
  "Professional degree"  = "Título profesional",
  "Doctoral degree"      = "Doctorado"
)

# ── Layout base Plotly ─────────────────────────────────────────────────────────
base_layout <- function(fig, height = 420, ...) {
  fig |> layout(
    paper_bgcolor = SURFACE,
    plot_bgcolor  = BG,
    font          = list(family = "system-ui, sans-serif", color = TEXT, size = 12),
    height        = height,
    margin        = list(l = 60, r = 20, t = 40, b = 60),
    xaxis = list(gridcolor = BORDER, linecolor = BORDER,
                 tickfont = list(color = MUTED),
                 title = list(font = list(color = MUTED))),
    yaxis = list(gridcolor = BORDER, linecolor = BORDER,
                 tickfont = list(color = MUTED),
                 title = list(font = list(color = MUTED))),
    legend = list(bgcolor = SURF2, bordercolor = BORDER,
                  font = list(color = MUTED, size = 11)),
    ...
  )
}

# ── Helpers UI ─────────────────────────────────────────────────────────────────
dash_meta  <- function(t) div(class = "dash-meta",  t)
dash_title <- function(t) h2(class  = "dash-title", t)
ctx_block  <- function(...) div(class = "ctx-block", ...)
insight_bl <- function(...) div(class = "insight",   ...)
src_bl     <- function(t)   p(class  = "src",        t)

# ── Cargar módulos de gráficas ─────────────────────────────────────────────────
r_files <- list.files("R", pattern = "\\.R$", full.names = TRUE)
invisible(lapply(r_files, source))

# ── Carga de datos (aquí para que chart*_ui() puedan acceder a all_data) ───────
.raw <- build_all_data()
all_data <- list(
  chart1  = .raw$chart1_ai_trust,
  chart2  = .raw$chart2_language_gap,
  chart3  = .raw$chart3_salary_lang,
  chart4  = .raw$chart4_experience_ai,
  chart5  = .raw$chart5_roles_heatmap,
  chart6  = .raw$chart6_regions,
  chart7  = .raw$chart7_satisfaction,
  chart8  = .raw$chart8_education_salary,
  chart9  = .raw$chart9_loved_wanted,
  chart10 = .raw$chart10_clustering
)
rm(.raw)
