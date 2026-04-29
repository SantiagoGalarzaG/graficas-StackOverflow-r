# Gráfica 10 — Segmentación de desarrolladores (bubble chart)
# X = años promedio programando, Y = salario mediano, tamaño = count
# color = rol, anillo exterior = % uso diario de IA

.sqrt_scale_10 <- function(val, val_max, r_min = 6, r_max = 32) {
  t <- val / max(val_max, 1)
  r_min + sqrt(t) * (r_max - r_min)
}

chart10_ui <- function() {
  tagList(
    dash_meta("Gráfica 10 — Perfiles de Desarrollador"),
    dash_title("Segmentación de desarrolladores: experiencia, salario y IA"),
    p(class = "dash-sub", HTML(paste0(
      "¿Qué perfil de desarrollador maximiza el salario? ",
      "¿Qué rol usa más IA diariamente? Esta gráfica posiciona cada segmento ",
      "en el espacio <em>años de experiencia × salario mediano</em>."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Cada burbuja = un segmento rol × experiencia. ",
      "Eje X = años promedio programando, eje Y = salario mediano anual, ",
      "tamaño = nº encuestados, color = rol. ",
      "El anillo exterior indica el <em>% que usa IA diariamente</em>.<br><br>",
      "<strong>Por qué importa:</strong> Muestra qué combinación de rol y experiencia ",
      "lleva a salarios más altos y mayor adopción de IA."
    ))),
    plotlyOutput("plot10", height = "560px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> Los <strong>Arquitectos Expert</strong> ocupan la esquina ",
      "superior derecha. Los roles con anillos más visibles (mayor uso diario de IA) ",
      "son <strong>Data/ML</strong> y <strong>Full-stack</strong>."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: DevType, YearsCode, ConvertedCompYearly, AISelect, JobSat")
  )
}

chart10_plot <- function(input, data) {
  df <- bind_rows(lapply(data$data, as.data.frame))
  df <- df[df$median_salary > 0 & df$mean_years > 0, ]
  df$exp_es <- ifelse(!is.na(EXP_ES[df$experience]), EXP_ES[df$experience], df$experience)

  count_max <- max(df$count, na.rm = TRUE)
  fmtK <- function(v) paste0("$", round(v / 1000), "k")

  fig <- plot_ly()

  for (role in unlist(data$roles)) {
    sub <- df[df$role == role, ]
    if (nrow(sub) == 0) next
    col <- ifelse(!is.na(ROLE_COLORS[role]), ROLE_COLORS[role], MUTED)

    for (i in seq_len(nrow(sub))) {
      row        <- sub[i, ]
      rad        <- .sqrt_scale_10(row$count, count_max)
      ai_opacity <- row$ai_daily_pct / 100 * 0.6

      # Anillo exterior (uso diario de IA)
      fig <- fig |> add_trace(
        type = "scatter", mode = "markers",
        x = row$mean_years, y = row$median_salary,
        marker = list(
          size    = (rad + 5) * 2,
          color   = "rgba(0,0,0,0)",
          opacity = ai_opacity,
          line    = list(color = col, width = 4)
        ),
        showlegend = FALSE, hoverinfo = "skip"
      )

      # Burbuja principal
      lbl <- if (rad >= 14) strsplit(role, "/")[[1]][1] else ""
      if (nchar(lbl) > 8) lbl <- substr(lbl, 1, 8)

      fig <- fig |> add_trace(
        type = "scatter",
        mode = if (nchar(lbl) > 0) "markers+text" else "markers",
        name = role,
        showlegend = FALSE,
        x = row$mean_years, y = row$median_salary,
        marker = list(
          size    = rad * 2,
          color   = col,
          opacity = 0.75,
          line    = list(color = "#0d1117", width = 1.5)
        ),
        text         = if (nchar(lbl) > 0) lbl else NULL,
        textposition = "middle center",
        textfont     = list(color = "#fff", size = 9),
        hovertemplate = paste0(
          "<b>", role, " · ", row$exp_es, "</b><br>",
          "Salario mediano: ", fmtK(row$median_salary), "<br>",
          "Años promedio programando: ", row$mean_years, "<br>",
          "Satisfacción media: ", round(row$mean_sat, 1), "/10<br>",
          "Usan IA diariamente: ", round(row$ai_daily_pct), "%<br>",
          "Tamaño del grupo: ", formatC(row$count, format = "d", big.mark = ","),
          "<extra></extra>"
        )
      )
    }
  }

  # Leyenda manual de roles
  for (role in unlist(data$roles)) {
    col <- ifelse(!is.na(ROLE_COLORS[role]), ROLE_COLORS[role], MUTED)
    fig <- fig |> add_trace(
      type = "scatter", mode = "markers",
      name = role, x = NA, y = NA,
      marker = list(size = 10, color = col, opacity = 0.75),
      showlegend = TRUE
    )
  }

  fig |> base_layout(
    height = 540,
    xaxis = list(
      gridcolor = BORDER, tickfont = list(color = MUTED),
      ticksuffix = " yrs",
      title = list(text = "Años promedio programando", font = list(color = MUTED))
    ),
    yaxis = list(
      tickprefix = "$", tickformat = ",",
      gridcolor = BORDER, tickfont = list(color = MUTED),
      title = list(text = "Salario anual mediano (USD)", font = list(color = MUTED))
    ),
    legend = list(
      title  = list(text = "Rol", font = list(color = MUTED, size = 11)),
      bgcolor = SURF2, bordercolor = BORDER,
      font   = list(color = MUTED, size = 10.5)
    ),
    margin = list(l = 70, r = 150, t = 40, b = 70)
  )
}
