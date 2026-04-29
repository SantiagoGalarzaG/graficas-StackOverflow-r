# Gráfica 2 — Brecha lenguajes usados vs deseados (mariposa)
# Indicador de brecha (+/-%) en el extremo derecho, igual que D3

chart2_ui <- function() {
  tagList(
    dash_meta("Gráfica 02 — Lenguajes de Programación"),
    dash_title("¿Qué lenguajes usan los devs y cuáles quieren usar?"),
    p(class = "dash-sub", HTML(paste0(
      "La <em>brecha entre uso actual y deseo</em> revela cuáles tecnologías están creciendo ",
      "y cuáles los devs prefieren evitar."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Uso actual (izquierda, azul) vs deseo (derecha, naranja). ",
      "Brecha verde = creciendo · roja = declinando.<br><br>",
      "<strong>Por qué importa:</strong> Captura el <em>momentum tecnológico</em> del sector."
    ))),
    sliderInput("chart2_n", "Número de lenguajes a mostrar",
                min = 5, max = 25, value = 20, step = 5, width = "320px"),
    plotlyOutput("plot2", height = "600px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> <strong>Python</strong> y <strong>TypeScript</strong> lideran ",
      "en deseo activo. <strong>PHP</strong> y <strong>Java</strong> muestran brechas negativas."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: LanguageHaveWorkedWith, LanguageWantToWorkWith")
  )
}

chart2_plot <- function(input, data) {
  n_show <- if (!is.null(input$chart2_n)) as.integer(input$chart2_n) else 20L
  langs <- bind_rows(lapply(data$languages, as.data.frame))
  langs <- langs[order(-langs$have_count), ][seq_len(min(n_show, nrow(langs))), ]
  langs$gap <- langs$want_pct - langs$have_pct

  max_p    <- max(langs$have_pct, langs$want_pct) * 1.28
  gap_col  <- ifelse(langs$gap > 0, "#3fb950", ifelse(langs$gap < 0, "#f85149", MUTED))
  gap_text <- paste0(ifelse(langs$gap > 0, "+", ""), round(langs$gap, 1), "%")

  tick_vals <- c(-40,-30,-20,-10,0,10,20,30,40,50,60,70)
  tick_text <- c("40%","30%","20%","10%","0","10%","20%","30%","40%","50%","60%","70%")

  plot_ly() |>
    add_trace(
      type = "bar", name = "Uso actual",
      x = -langs$have_pct, y = langs$language, orientation = "h",
      marker = list(color = ACCENT, opacity = 0.85),
      customdata = langs$have_pct,
      hovertemplate = "<b>%{y}</b><br>Uso actual: %{customdata:.1f}%<extra></extra>"
    ) |>
    add_trace(
      type = "bar", name = "Desea usar",
      x = langs$want_pct, y = langs$language, orientation = "h",
      marker = list(color = ACCENT2, opacity = 0.85),
      hovertemplate = "<b>%{y}</b><br>Desea usar: %{x:.1f}%<extra></extra>"
    ) |>
    add_trace(
      type = "scatter", mode = "text",
      x = rep(max_p * 0.97, nrow(langs)), y = langs$language,
      text = gap_text,
      textfont = list(color = gap_col, size = 10.5, family = "system-ui"),
      showlegend = FALSE, hoverinfo = "skip"
    ) |>
    base_layout(
      height = 580,
      barmode = "overlay",
      xaxis = list(
        range     = c(-max_p, max_p),
        tickvals  = tick_vals, ticktext = tick_text,
        gridcolor = BORDER,
        title     = list(text = "← Uso actual  |  Desea usar →",
                         font = list(color = MUTED))
      ),
      yaxis = list(
        categoryorder = "array", categoryarray = langs$language,
        tickfont = list(color = TEXT, size = 10.5), gridcolor = BORDER
      )
    )
}
