# Gráfica 3 — Distribución salarial por lenguaje (box plots personalizados horizontales)
# Color por mediana: escala secuencial #30363d → #58a6ff (igual que D3)

.salary_color <- function(p50, p50_min, p50_max) {
  t <- if (p50_max > p50_min) (p50 - p50_min) / (p50_max - p50_min) else 0.5
  t <- max(0, min(1, t))
  r <- round(0x30 + t * (0x58 - 0x30))
  g <- round(0x36 + t * (0xa6 - 0x36))
  b <- round(0x3d + t * (0xff - 0x3d))
  sprintf("rgb(%d,%d,%d)", r, g, b)
}

chart3_ui <- function() {
  tagList(
    dash_meta("Gráfica 03 — Compensación"),
    dash_title("¿Qué lenguajes pagan mejor?"),
    p(class = "dash-sub", HTML(paste0(
      "El salario varía enormemente según el lenguaje. Esta gráfica compara la ",
      "<em>distribución completa</em>: mediana, IQR y percentiles extremos."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Salarios anuales USD por lenguaje: mediana, P25–P75 y P10–P90.<br><br>",
      "<strong>Por qué importa:</strong> Los lenguajes más lucrativos no siempre son los más populares."
    ))),
    fluidRow(
      column(6, sliderInput("chart3_n", "Número de lenguajes a mostrar",
                            min = 5, max = 18, value = 15, step = 1, width = "100%")),
      column(6, radioButtons("chart3_sort", "Ordenar por mediana",
                             choices = c("Mayor a menor" = "desc", "Menor a mayor" = "asc"),
                             selected = "desc", inline = TRUE))
    ),
    plotlyOutput("plot3"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> <strong>Rust, Go y Scala</strong> lideran en mediana. ",
      "<strong>PHP, VBA y Bash</strong> están en la parte baja."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: ConvertedCompYearly, LanguageHaveWorkedWith")
  )
}

chart3_plot <- function(input, data) {
  n_show   <- if (!is.null(input$chart3_n))    as.integer(input$chart3_n)    else 15L
  sort_dir <- if (!is.null(input$chart3_sort)) input$chart3_sort             else "desc"

  df <- bind_rows(lapply(data$data, as.data.frame))
  if (sort_dir == "desc") {
    df <- df[order(-df$p50), ][seq_len(min(n_show, nrow(df))), ]
    df <- df[order(df$p50), ]          # ascendente para que mayor quede arriba en h-bar
  } else {
    df <- df[order(df$p50), ][seq_len(min(n_show, nrow(df))), ]
    df <- df[order(-df$p50), ]         # descendente para que menor quede arriba
  }

  fmtK <- function(v) paste0("$", round(v / 1000), "k")

  p50_min <- min(df$p50, na.rm = TRUE)
  p50_max <- max(df$p50, na.rm = TRUE)

  fig <- plot_ly()

  for (i in seq_len(nrow(df))) {
    row <- df[i, ]
    col <- .salary_color(row$p50, p50_min, p50_max)
    lng <- row$language

    # Bigote P10–P90
    fig <- fig |> add_trace(
      type = "scatter", mode = "lines",
      x = c(row$p10, row$p90), y = c(lng, lng),
      line = list(color = MUTED, width = 1.5),
      showlegend = FALSE, hoverinfo = "skip"
    )
    # Tapas del bigote
    for (xv in c(row$p10, row$p90)) {
      fig <- fig |> add_trace(
        type = "scatter", mode = "markers",
        x = c(xv), y = c(lng),
        marker = list(symbol = "line-ns", size = 10, color = MUTED,
                      line = list(color = MUTED, width = 1.5)),
        showlegend = FALSE, hoverinfo = "skip"
      )
    }
    # Caja IQR
    fig <- fig |> add_trace(
      type = "bar",
      x = c(row$p75 - row$p25), y = c(lng),
      base = row$p25,
      orientation = "h",
      marker = list(color = col, opacity = 0.75, line = list(width = 0)),
      width = 0.7,
      showlegend = FALSE,
      hovertemplate = paste0(
        "<b>", lng, "</b><br>",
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
      x = c(row$p50), y = c(lng),
      marker = list(symbol = "line-ns", size = 18, color = "#fff",
                    line = list(color = "#fff", width = 2.5)),
      showlegend = FALSE, hoverinfo = "skip"
    )
  }

  fig |> base_layout(
    height = max(420, nrow(df) * 44 + 80),
    showlegend = FALSE,
    barmode = "overlay",
    xaxis = list(
      tickprefix = "$", tickformat = ",",
      gridcolor = BORDER,
      title = list(text = "Salario anual (USD)", font = list(color = MUTED))
    ),
    yaxis = list(
      tickfont = list(color = TEXT, size = 10.5),
      gridcolor = BORDER,
      categoryorder = "array",
      categoryarray = df$language
    ),
    margin = list(l = 100, r = 20, t = 30, b = 60)
  )
}
