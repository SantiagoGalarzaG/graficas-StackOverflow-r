# Gráfica 7 — Popularidad vs Satisfacción por IDE (scatter cuadrantes)
# Anillo exterior por rol dominante (igual que D3), sqrt size scale

chart7_ui <- function() {
  tagList(
    dash_meta("Gráfica 07 — Entornos de Desarrollo"),
    dash_title("Popularidad vs. Satisfacción: el mapa de los IDEs"),
    p(class = "dash-sub", HTML(paste0(
      "No todos los IDEs populares hacen felices a sus usuarios. ",
      "Esta gráfica cruza <em>adopción</em> con <em>satisfacción laboral media</em>."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Eje X = popularidad (% devs que lo usan), ",
      "eje Y = satisfacción media (1–10), tamaño = nº usuarios, color = rol dominante.<br><br>",
      "<strong>Cuadrantes:</strong> Herramienta estrella · Nicho satisfecho · ",
      "Popular pero insatisfecho · Marginal."
    ))),
    plotlyOutput("plot7", height = "540px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> <strong>VS Code</strong> es la herramienta estrella. ",
      "Algunos IDEs corporativos caen en el cuadrante «popular pero insatisfecho»."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: DevEnvsHaveWorkedWith, JobSat, DevType")
  )
}

chart7_plot <- function(input, data) {
  df <- bind_rows(lapply(data$data, function(d) {
    data.frame(
      tool = d$tool, n = d$n,
      usage_pct = d$usage_pct, mean_sat = d$mean_sat,
      median_sat = d$median_sat, dominant_role = d$dominant_role,
      stringsAsFactors = FALSE
    )
  }))

  x_max  <- max(df$usage_pct, na.rm = TRUE) * 1.12
  y_min  <- min(df$mean_sat,  na.rm = TRUE) - 0.3
  y_max  <- max(df$mean_sat,  na.rm = TRUE) + 0.2
  x_mid  <- x_max * 0.35
  y_mid  <- mean(df$mean_sat, na.rm = TRUE)
  n_max  <- max(df$n,         na.rm = TRUE)

  # Escala sqrt: dominio [0, n_max] → radio [5, 26] igual que D3
  r_sqrt <- function(n) 5 + sqrt(n / max(n_max, 1)) * 21

  x_range <- c(0, x_max)
  y_range <- c(y_min, y_max)

  # Cuadrantes como shapes
  quad_shapes <- list(
    list(type="rect", x0=0,     y0=y_mid, x1=x_mid,  y1=y_max,
         fillcolor=ACCENT3,  opacity=0.045, line=list(width=0)),
    list(type="rect", x0=x_mid, y0=y_mid, x1=x_max,  y1=y_max,
         fillcolor=ACCENT,   opacity=0.045, line=list(width=0)),
    list(type="rect", x0=0,     y0=y_min, x1=x_mid,  y1=y_mid,
         fillcolor="#d29922", opacity=0.045, line=list(width=0)),
    list(type="rect", x0=x_mid, y0=y_min, x1=x_max,  y1=y_mid,
         fillcolor="#f85149", opacity=0.045, line=list(width=0)),
    # Líneas umbral
    list(type="line", x0=x_mid, x1=x_mid, y0=y_min, y1=y_max,
         line=list(color=BORDER, dash="dot", width=1)),
    list(type="line", x0=0, x1=x_max, y0=y_mid, y1=y_mid,
         line=list(color=BORDER, dash="dot", width=1))
  )

  quad_annots <- list(
    list(x=8,       y=y_max - 0.05, text="Nicho satisfecho",
         showarrow=FALSE, font=list(color=ACCENT3,  size=10.5), opacity=0.65,
         xanchor="left", yanchor="top"),
    list(x=x_max - 0.5, y=y_max - 0.05, text="Herramienta estrella",
         showarrow=FALSE, font=list(color=ACCENT,   size=10.5), opacity=0.65,
         xanchor="right", yanchor="top"),
    list(x=8,       y=y_min + 0.05, text="Marginal",
         showarrow=FALSE, font=list(color="#d29922", size=10.5), opacity=0.65,
         xanchor="left", yanchor="bottom"),
    list(x=x_max - 0.5, y=y_min + 0.05, text="Popular pero insatisfecho",
         showarrow=FALSE, font=list(color="#f85149", size=10.5), opacity=0.65,
         xanchor="right", yanchor="bottom")
  )

  fig <- plot_ly()

  for (role in unique(df$dominant_role)) {
    sub <- df[df$dominant_role == role, ]
    col <- ifelse(!is.na(ROLE_COLORS[role]), ROLE_COLORS[role], MUTED)

    for (i in seq_len(nrow(sub))) {
      row <- sub[i, ]
      rad <- r_sqrt(row$n)
      show_label <- row$usage_pct > x_max * 0.22 || row$mean_sat > y_mid + 0.6

      # Anillo exterior
      fig <- fig |> add_trace(
        type = "scatter", mode = "markers",
        x = row$usage_pct, y = row$mean_sat,
        marker = list(
          size    = (rad + 4) * 2,
          color   = "rgba(0,0,0,0)",
          opacity = 0.35,
          line    = list(color = col, width = 3)
        ),
        showlegend = FALSE, hoverinfo = "skip"
      )

      # Burbuja principal
      fig <- fig |> add_trace(
        type = "scatter",
        mode = if (show_label) "markers+text" else "markers",
        name = role, showlegend = FALSE,
        x = row$usage_pct, y = row$mean_sat,
        marker = list(
          size    = rad * 2,
          color   = col,
          opacity = 0.78,
          line    = list(color = col, width = 2)
        ),
        text         = if (show_label) row$tool else NULL,
        textposition = "top center",
        textfont     = list(color = TEXT, size = 9.5),
        hovertemplate = paste0(
          "<b>", row$tool, "</b><br>",
          "Popularidad: ", round(row$usage_pct, 1), "%<br>",
          "Satisfacción: ", round(row$mean_sat, 2), "/10<br>",
          "Rol: ", role,
          "<extra></extra>"
        )
      )
    }
  }

  # Leyenda manual de roles
  for (role in unique(df$dominant_role)) {
    col <- ifelse(!is.na(ROLE_COLORS[role]), ROLE_COLORS[role], MUTED)
    fig <- fig |> add_trace(
      type = "scatter", mode = "markers",
      name = role, x = NA, y = NA,
      marker = list(size = 10, color = col, opacity = 0.78),
      showlegend = TRUE
    )
  }

  fig |> base_layout(
    height = 520,
    shapes      = quad_shapes,
    annotations = quad_annots,
    xaxis = list(
      ticksuffix = "%", gridcolor = BORDER, range = x_range,
      title = list(text = "% de desarrolladores que usan el entorno",
                   font = list(color = MUTED))
    ),
    yaxis = list(
      gridcolor = BORDER, range = y_range,
      title = list(text = "Satisfacción laboral media (1–10)",
                   font = list(color = MUTED))
    ),
    legend = list(
      title  = list(text = "Rol dominante", font = list(color = MUTED, size = 11)),
      bgcolor = SURF2, bordercolor = BORDER,
      font   = list(color = MUTED, size = 10.5)
    ),
    margin = list(l = 60, r = 160, t = 50, b = 70)
  )
}
