# Gráfica 9 — Tecnologías más amadas vs más deseadas
# X = admired_pct, Y = wanted_pct (igual que D3)
# Color continuo RdYlGn por momentum

NOTABLE_9 <- c("Python","JavaScript","TypeScript","Rust","Go","Kotlin",
               "SQL","React","Swift","Dart","C++","Java")

.rdylgn <- function(t) {
  t <- max(0, min(1, t))
  if (t <= 0.5) {
    u <- t * 2
    r <- round(0xf8 + u * (0xd2 - 0xf8))
    g <- round(0x51 + u * (0x99 - 0x51))
    b <- round(0x49 + u * (0x22 - 0x49))
  } else {
    u <- (t - 0.5) * 2
    r <- round(0xd2 + u * (0x3f - 0xd2))
    g <- round(0x99 + u * (0xb9 - 0x99))
    b <- round(0x22 + u * (0x50 - 0x22))
  }
  sprintf("rgb(%d,%d,%d)", r, g, b)
}

chart9_ui <- function() {
  tagList(
    dash_meta("Gráfica 09 — Tendencias Tecnológicas"),
    dash_title("Las tecnologías más amadas y más codiciadas del sector"),
    p(class = "dash-sub", HTML(paste0(
      "Más allá del uso actual, los devs votan con sus preferencias. ",
      "Esta gráfica muestra qué tecnologías son las más <em>admiradas</em> ",
      "y las más <em>deseadas</em>."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> ",
      "Eje X = % que admiran la tecnología. ",
      "Eje Y = % que desean usarla el próximo año. ",
      "El color refleja el <em>momentum</em> (verde = ganando, rojo = perdiendo).<br><br>",
      "<strong>Cuadrantes:</strong> Superior derecha = Establecidas y amadas. ",
      "Superior izquierda = Estrellas en ascenso."
    ))),
    plotlyOutput("plot9", height = "540px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> <strong>Rust</strong> lidera en admiración por quinto año. ",
      "<strong>Python</strong> domina en deseo absoluto. ",
      "<strong>TypeScript</strong> tiene momentum sostenido."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: LanguageAdmired, LanguageWantToWorkWith")
  )
}

chart9_plot <- function(input, data) {
  items <- Filter(function(d) {
    !is.null(d$admired_pct) && !is.null(d$wanted_pct) &&
    (d$admired_pct > 0.5 || d$wanted_pct > 0.5)
  }, data$data)
  df <- bind_rows(lapply(items, as.data.frame))

  x_max <- max(df$admired_pct, na.rm = TRUE) * 1.1
  y_max <- max(df$wanted_pct,  na.rm = TRUE) * 1.1
  x_mid <- x_max / 2
  y_mid <- y_max / 2

  # Escala sqrt de tamaño (igual que D3 scaleSqrt range [4,20])
  total_max <- max(df$admired_pct + df$wanted_pct, na.rm = TRUE)
  r_scale <- function(total) {
    t <- total / max(total_max, 1e-6)
    (4 + sqrt(t) * 16) * 2
  }

  # Normalizar momentum para color
  mom_min   <- min(df$momentum, na.rm = TRUE)
  mom_max   <- max(df$momentum, na.rm = TRUE)
  mom_range <- max(mom_max - mom_min, 1e-6)

  fig <- plot_ly()

  # Cuadrantes como shapes + anotaciones
  quad_shapes <- list(
    list(type="rect", x0=0, y0=0,     x1=x_mid, y1=y_mid,
         fillcolor=ACCENT3,  opacity=0.04, line=list(width=0)),
    list(type="rect", x0=x_mid, y0=0, x1=x_max, y1=y_mid,
         fillcolor=ACCENT,   opacity=0.04, line=list(width=0)),
    list(type="rect", x0=0, y0=y_mid, x1=x_mid, y1=y_max,
         fillcolor="#f85149", opacity=0.04, line=list(width=0)),
    list(type="rect", x0=x_mid, y0=y_mid, x1=x_max, y1=y_max,
         fillcolor="#d29922", opacity=0.04, line=list(width=0)),
    # Línea diagonal admired = wanted
    list(type="line", x0=0, y0=0,
         x1=min(x_max, y_max), y1=min(x_max, y_max),
         line=list(color=BORDER, dash="dot", width=1))
  )

  quad_annots <- list(
    list(x=1,     y=y_mid - 1.5, text="Estrellas en ascenso",
         showarrow=FALSE, font=list(color=ACCENT3, size=11), opacity=0.6,
         xanchor="left",  yanchor="top"),
    list(x=x_max - 1, y=y_mid - 1.5, text="Establecidas y amadas",
         showarrow=FALSE, font=list(color=ACCENT, size=11), opacity=0.6,
         xanchor="right", yanchor="top"),
    list(x=1,     y=1.5, text="En declive",
         showarrow=FALSE, font=list(color="#f85149", size=11), opacity=0.6,
         xanchor="left",  yanchor="bottom"),
    list(x=x_max - 1, y=1.5, text="Nicho / Estable",
         showarrow=FALSE, font=list(color="#d29922", size=11), opacity=0.6,
         xanchor="right", yanchor="bottom")
  )

  for (i in seq_len(nrow(df))) {
    row     <- df[i, ]
    mom     <- if (!is.na(row$momentum)) row$momentum else 0
    t_color <- (mom - mom_min) / mom_range
    col     <- .rdylgn(t_color)
    total   <- row$admired_pct + row$wanted_pct
    sz      <- r_scale(total)
    is_notable <- row$technology %in% NOTABLE_9

    fig <- fig |> add_trace(
      type = "scatter", mode = if (is_notable) "markers+text" else "markers",
      name = row$technology, showlegend = FALSE,
      x = row$admired_pct, y = row$wanted_pct,
      marker = list(
        size = sz, color = col, opacity = 0.85,
        line = list(color = "#0d1117", width = 1.2)
      ),
      text          = if (is_notable) row$technology else NULL,
      textposition  = "middle right",
      textfont      = list(color = TEXT, size = 10),
      hovertemplate = paste0(
        "<b>", row$technology, "</b><br>",
        "Admirada por: ", round(row$admired_pct, 1), "%<br>",
        "Deseada por: ",  round(row$wanted_pct,  1), "%<br>",
        "Impulso: ",      ifelse(mom >= 0, paste0("+", round(mom)), round(mom)),
        "<extra></extra>"
      )
    )
  }

  fig |> base_layout(
    height = 520,
    shapes      = quad_shapes,
    annotations = quad_annots,
    xaxis = list(
      ticksuffix = "%", gridcolor = BORDER, tickfont = list(color = MUTED),
      range = c(0, x_max),
      title = list(text = "% de encuestados que admiran esta tecnología",
                   font = list(color = MUTED))
    ),
    yaxis = list(
      ticksuffix = "%", gridcolor = BORDER, tickfont = list(color = MUTED),
      range = c(0, y_max),
      title = list(text = "% que desean usarla el próximo año",
                   font = list(color = MUTED))
    ),
    margin = list(l = 60, r = 20, t = 50, b = 70)
  )
}
