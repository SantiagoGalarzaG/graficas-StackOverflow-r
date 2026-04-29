# Gráfica 4 — Frecuencia de uso de IA por nivel de experiencia (barras VERTICALES apiladas)
# Las claves del JSON usan em-dash (U+2014): "No — won't use", "No — plan soon"

# Mapa clave-JSON → color (mismos hex que D3)
AI_COLORS_4 <- c(
  "No — won't use" = "#f85149",
  "No — plan soon" = "#d29922",
  "Monthly/rarely"      = "#8b949e",
  "Weekly"              = "#3fb950",
  "Daily"               = "#58a6ff"
)

# Mapa clave-JSON → etiqueta en español
AI_LABELS_4 <- c(
  "No — won't use" = "No, no la usará",
  "No — plan soon" = "No, pero planea usarla",
  "Monthly/rarely"      = "Mensual/raramente",
  "Weekly"              = "Semanalmente",
  "Daily"               = "Diariamente"
)

chart4_ui <- function() {
  tagList(
    dash_meta("Gráfica 04 — Adopción de IA"),
    dash_title("¿Cómo varía el uso de IA según la experiencia?"),
    p(class = "dash-sub", HTML(paste0(
      "¿Los más experimentados adoptan más la IA o la rechazan? ",
      "Aquí se ve la <em>frecuencia de uso</em> cruzada con la experiencia."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> % de devs en cada nivel de experiencia que usa IA ",
      "con distintas frecuencias.<br><br>",
      "<strong>Por qué importa:</strong> Revela si hay brecha generacional en la adopción de IA."
    ))),
    plotlyOutput("plot4", height = "420px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> Los <strong>Junior</strong> lideran en uso frecuente. ",
      "Los <strong>Expert</strong> tienen la mayor tasa de rechazo activo."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: AISelect, YearsCode")
  )
}

chart4_plot <- function(input, data) {
  df        <- bind_rows(lapply(data$data, as.data.frame))
  ai_order  <- unlist(data$ai_order)   # claves inglesas originales del JSON
  exp_order <- unlist(data$exp_order)

  # Etiquetas del eje X en español
  exp_labels <- vapply(exp_order, function(e) {
    lbl <- EXP_ES[e]; if (!is.na(lbl)) lbl else e
  }, character(1), USE.NAMES = FALSE)

  # Normalizar a 100 % por grupo de experiencia
  totals     <- tapply(df$pct, df$experience, sum)
  df$pct_norm <- df$pct / totals[df$experience] * 100

  fig <- plot_ly()
  for (ai in ai_order) {
    sub <- df[df$ai_usage == ai, ]              # match en clave inglesa exacta
    sub <- sub[match(exp_order, sub$experience), ]  # reordenar

    col    <- AI_COLORS_4[ai]
    if (is.na(col)) col <- MUTED
    lbl_es <- AI_LABELS_4[ai]
    if (is.na(lbl_es)) lbl_es <- ai

    fig <- fig |> add_trace(
      type = "bar", name = lbl_es,
      x    = exp_labels,
      y    = sub$pct_norm,
      marker = list(color = col, opacity = 0.88),
      text = ifelse(
        !is.na(sub$pct_norm) & sub$pct_norm >= 8,
        paste0(round(sub$pct_norm), "%"), ""
      ),
      textposition    = "inside",
      insidetextfont  = list(color = "rgba(255,255,255,0.9)", size = 11),
      hovertemplate   = paste0("<b>%{x}</b><br>", lbl_es, ": %{y:.1f}%<extra></extra>")
    )
  }

  fig |> base_layout(
    height  = 420,
    barmode = "stack",
    xaxis = list(
      categoryorder = "array", categoryarray = exp_labels,
      tickfont = list(color = TEXT, size = 11.5), gridcolor = BORDER
    ),
    yaxis = list(
      ticksuffix = "%", range = c(0, 100), gridcolor = BORDER,
      title = list(text = "% dentro del grupo de experiencia", font = list(color = MUTED))
    ),
    legend = list(
      bgcolor = SURF2, bordercolor = BORDER, borderwidth = 1,
      font = list(color = MUTED, size = 11), traceorder = "normal"
    ),
    margin = list(l = 60, r = 20, t = 40, b = 60)
  )
}
