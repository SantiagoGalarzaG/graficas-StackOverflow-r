# Gráfica 6 — Salario por región con brecha LATAM
# Country dots, anotación multiplicador vs EE.UU., línea mediana global

chart6_ui <- function() {
  data    <- all_data$chart6
  latam_pct <- round((1 - data$latam_median / data$eu_median)    * 100)
  us_pct    <- round((1 - data$latam_median / data$nafta_median) * 100)

  tagList(
    dash_meta("Gráfica 06 — Brecha Salarial Global"),
    dash_title("Salario por región: la brecha con América Latina"),
    p(class = "dash-sub", HTML(paste0(
      "Un desarrollador en <em>América Latina</em> gana en mediana ",
      "<em>", us_pct, "% menos</em> que uno en EE.UU. y ",
      "<em>", latam_pct, "% menos</em> que en Europa Occidental."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> Distribución salarial anual (USD) por región: ",
      "barra = mediana, banda oscura = IQR, banda tenue = P10–P90. ",
      "Los puntos son países individuales.<br><br>",
      "<strong>Por qué importa:</strong> La brecha refleja poder adquisitivo local, ",
      "tipo de cambio y demanda de mercado, <em>no diferencias de talento</em>."
    ))),
    p(id = "latam-gap",
      style = paste0("color:", ACCENT2, ";font-size:12px;font-weight:700;margin:0 0 4px"),
      paste0("Brecha LATAM vs Europa Occ.: ", latam_pct, "% menos | vs EE.UU.: ", us_pct, "% menos")
    ),
    checkboxGroupInput(
      "chart6_regions",
      label    = "Regiones a mostrar",
      choices  = sapply(data$regions, function(r) r$region),
      selected = sapply(data$regions, function(r) r$region),
      inline   = TRUE
    ),
    plotlyOutput("plot6", height = "500px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> América Latina tiene una mediana de ",
      "<strong>$", formatC(data$latam_median, format="d", big.mark=","), "/año</strong> frente a ",
      "<strong>$", formatC(data$nafta_median, format="d", big.mark=","), "/año</strong> de EE.UU.: ",
      "una brecha de ~",
      round(data$nafta_median / data$latam_median), "×."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: ConvertedCompYearly, Country")
  )
}

chart6_plot <- function(input, data) {
  fmtK <- function(v) paste0("$", round(v / 1000), "k")

  selected <- if (!is.null(input$chart6_regions) && length(input$chart6_regions) > 0)
                input$chart6_regions
              else
                sapply(data$regions, function(r) r$region)

  regions_list <- Filter(function(r) r$region %in% selected, data$regions)
  if (length(regions_list) == 0) regions_list <- data$regions

  regions <- bind_rows(lapply(regions_list, function(r) {
    data.frame(
      region   = r$region,  n       = r$n,
      p10      = r$p10,     p25     = r$p25,
      p50      = r$p50,     p75     = r$p75,
      p90      = r$p90,     is_latam = isTRUE(r$is_latam),
      stringsAsFactors = FALSE
    )
  }))
  regions <- regions[order(regions$p50), ]

  fig <- plot_ly()

  for (i in seq_len(nrow(regions))) {
    row      <- regions[i, ]
    col      <- ifelse(!is.na(REGION_COLORS[row$region]), REGION_COLORS[row$region], MUTED)
    is_latam <- isTRUE(row$is_latam)

    # Banda P10–P90 muy tenue
    fig <- fig |>
      add_trace(
        type = "bar", x = row$p90 - row$p10, y = row$region, base = row$p10,
        orientation = "h", marker = list(color = col, opacity = 0.15),
        showlegend = FALSE, hoverinfo = "skip"
      ) |>
      add_trace(
        type = "bar", x = row$p75 - row$p25, y = row$region, base = row$p25,
        orientation = "h",
        marker = list(color = col, opacity = if (is_latam) 0.5 else 0.35),
        showlegend = FALSE, hoverinfo = "skip"
      ) |>
      add_trace(
        type = "bar", x = row$p50, y = row$region, base = 0,
        orientation = "h",
        marker = list(color = col, opacity = if (is_latam) 1.0 else 0.75),
        name = row$region, showlegend = FALSE,
        hovertemplate = paste0(
          "<b>", row$region, "</b><br>",
          "Mediana: ", fmtK(row$p50), "<br>",
          "P25–P75: ", fmtK(row$p25), " – ", fmtK(row$p75), "<br>",
          "n: ", formatC(row$n, format = "d", big.mark = ","), "<extra></extra>"
        )
      )
  }

  # Country dots (puntos por país sobre cada banda)
  for (reg in regions_list) {
    if (!is.null(reg$countries) && length(reg$countries) > 0) {
      reg_name <- reg$region
      col      <- ifelse(!is.na(REGION_COLORS[reg_name]), REGION_COLORS[reg_name], MUTED)
      ctry_med <- sapply(reg$countries, function(c) as.numeric(c$median))
      ctry_lbl <- sapply(reg$countries, function(c) c$country)

      fig <- fig |> add_trace(
        type = "scatter", mode = "markers",
        x = ctry_med, y = rep(reg_name, length(ctry_med)),
        marker = list(size = 7, color = col, opacity = 0.7,
                      line = list(color = "#0d1117", width = 0.8)),
        text = ctry_lbl,
        hovertemplate = "<b>%{text}</b><br>Mediana: $%{x:,.0f}<extra></extra>",
        showlegend = FALSE
      )
    }
  }

  # Anotación multiplicador vs EE.UU. para LATAM
  annots <- list()
  for (reg in regions_list) {
    if (isTRUE(reg$is_latam) && !is.null(data$nafta_median) && data$nafta_median > 0) {
      mult <- round(data$nafta_median / reg$p50, 1)
      col  <- REGION_COLORS["América Latina"]
      annots <- c(annots, list(list(
        x = reg$p50, y = reg$region,
        text = paste0(mult, "× menos que EE.UU."),
        showarrow = FALSE,
        font = list(color = col, size = 10),
        xshift = 56, yshift = 10, xanchor = "left"
      )))
    }
  }

  # Línea de mediana global (shape, yref=paper para cubrir todo el eje)
  global_shape <- list(list(
    type = "line",
    x0 = data$global_median, x1 = data$global_median,
    y0 = 0, y1 = 1, yref = "paper",
    line = list(color = MUTED, dash = "dash", width = 1)
  ))

  fig |> base_layout(
    height = 480, barmode = "overlay", showlegend = FALSE,
    shapes      = global_shape,
    annotations = annots,
    xaxis = list(
      tickprefix = "$", tickformat = ",", gridcolor = BORDER,
      title = list(
        text = "Salario anual (USD) — barra = mediana, bandas = IQR y P10–P90",
        font = list(color = MUTED)
      )
    ),
    yaxis = list(
      categoryorder = "array", categoryarray = regions$region,
      tickfont = list(color = TEXT, size = 11), gridcolor = BORDER
    )
  )
}
