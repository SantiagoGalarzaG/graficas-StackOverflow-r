# Gráfica 8 — Educación y salario (box plots VERTICALES, Tableau10, línea tendencia)

TABLEAU10_8 <- c(
  "#4e79a7","#f28e2b","#e15759","#76b7b2","#59a14f",
  "#edc948","#b07aa1","#ff9da7","#9c755f","#bab0ac"
)

chart8_ui <- function() {
  tagList(
    dash_meta("Gráfica 08 — Educación"),
    dash_title("¿Vale la pena el título universitario para un dev?"),
    p(class = "dash-sub", HTML(paste0(
      "El nivel educativo tiene un impacto no lineal en el salario. ",
      "Los <em>autodidactas/bootcamp</em> superan en mediana a muchos graduados."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Distribución salarial por nivel educativo: ",
      "mediana, IQR P25–P75 y rango P10–P90.<br><br>",
      "<strong>Por qué importa:</strong> Muestra el ROI real de cada trayectoria de aprendizaje."
    ))),
    plotlyOutput("plot8", height = "500px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> El <strong>doctorado</strong> tiene la mediana más alta. ",
      "Los <strong>autodidactas</strong> superan en mediana a quienes estudiaron sin concluir."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: ConvertedCompYearly, EdLevel")
  )
}

chart8_plot <- function(input, data) {
  df <- bind_rows(lapply(data$data, as.data.frame))
  df$edu_es <- ifelse(!is.na(ED_ES[df$education]), ED_ES[df$education], df$education)
  df <- df[!is.na(df$p50), ]
  df$ord <- match(df$education, unlist(data$order))
  df <- df[order(df$ord), ]

  fmtK <- function(v) paste0("$", round(v / 1000), "k")

  fig <- plot_ly()

  for (i in seq_len(nrow(df))) {
    row <- df[i, ]
    col <- TABLEAU10_8[((i - 1) %% length(TABLEAU10_8)) + 1]
    edu <- row$edu_es

    # Bigote P10–P90
    fig <- fig |> add_trace(
      type = "scatter", mode = "lines",
      x = c(edu, edu), y = c(row$p10, row$p90),
      line = list(color = MUTED, width = 1.5),
      showlegend = FALSE, hoverinfo = "skip"
    )
    # Tapas del bigote
    for (yv in c(row$p10, row$p90)) {
      fig <- fig |> add_trace(
        type = "scatter", mode = "markers",
        x = c(edu), y = c(yv),
        marker = list(symbol = "line-ew", size = 12, color = MUTED,
                      line = list(color = MUTED, width = 1.5)),
        showlegend = FALSE, hoverinfo = "skip"
      )
    }
    # Caja IQR (barra vertical)
    fig <- fig |> add_trace(
      type = "bar",
      x = c(edu), y = c(row$p75 - row$p25),
      base = row$p25,
      marker = list(color = col, opacity = 0.75, line = list(width = 0)),
      width = 0.55,
      showlegend = FALSE,
      hovertemplate = paste0(
        "<b>", edu, "</b><br>",
        "P10: ", fmtK(row$p10), "<br>",
        "P25: ", fmtK(row$p25), "<br>",
        "Mediana: ", fmtK(row$p50), "<br>",
        "P75: ", fmtK(row$p75), "<br>",
        "P90: ", fmtK(row$p90), "<br>",
        "n: ", formatC(row$n, format = "d", big.mark = ","),
        "<extra></extra>"
      )
    )
    # Línea de mediana
    fig <- fig |> add_trace(
      type = "scatter", mode = "markers",
      x = c(edu), y = c(row$p50),
      marker = list(symbol = "line-ew", size = 22, color = "#fff",
                    line = list(color = "#fff", width = 2.5)),
      showlegend = FALSE, hoverinfo = "skip"
    )
  }

  # Línea de tendencia de medianas
  fig <- fig |> add_trace(
    type = "scatter", mode = "lines",
    x = df$edu_es, y = df$p50,
    line = list(color = ACCENT2, width = 1.5, dash = "dot"),
    opacity = 0.6,
    showlegend = FALSE, hoverinfo = "skip"
  )

  fig |> base_layout(
    height = 500,
    showlegend = FALSE,
    barmode = "overlay",
    xaxis = list(
      tickfont = list(color = TEXT, size = 10),
      tickangle = -30,
      categoryorder = "array",
      categoryarray = df$edu_es,
      gridcolor = BORDER
    ),
    yaxis = list(
      tickprefix = "$", tickformat = ",",
      gridcolor = BORDER,
      tickfont = list(color = MUTED),
      title = list(text = "Salario anual (USD)", font = list(color = MUTED))
    ),
    margin = list(l = 70, r = 20, t = 30, b = 110)
  )
}
