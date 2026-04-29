# Gráfica 5 — Heatmap de frameworks e IDEs por rol

chart5_ui <- function() {
  tagList(
    dash_meta("Gráfica 05 — Ecosistema de Herramientas"),
    dash_title("¿Qué frameworks e IDEs usa cada rol?"),
    p(class = "dash-sub", HTML(paste0(
      "Cada rol tiene su propio ecosistema. Esta gráfica muestra la ",
      "<em>penetración de frameworks e IDEs</em> dentro de cada tipo de rol."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> % de uso de cada herramienta por rol. ",
      "A más intenso el color, mayor adopción.<br><br>",
      "<strong>Por qué importa:</strong> Ayuda en decisiones de contratación y formación."
    ))),
    radioButtons("c5_tab", label = NULL,
      choices  = c("Frameworks" = "fw", "IDEs" = "ide"),
      selected = "fw", inline = TRUE
    ),
    plotlyOutput("plot5", height = "400px"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> <strong>VS Code</strong> domina como IDE transversal. ",
      "React lidera en Front-end, Node.js en Full-stack."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: WebframeHaveWorkedWith, DevEnvsHaveWorkedWith, DevType")
  )
}

chart5_plot <- function(input, data) {
  use_ides <- !is.null(input$c5_tab) && input$c5_tab == "ide"
  key      <- if (use_ides) "ides"       else "frameworks"
  top_key  <- if (use_ides) "top_ides"   else "top_frameworks"

  df_raw   <- bind_rows(lapply(data[[key]], as.data.frame))
  top_tools <- unlist(data[[top_key]])[1:15]
  roles     <- unlist(data$roles)

  df_filt <- df_raw[df_raw$tool %in% top_tools, ]
  pivot <- df_filt |>
    select(role, tool, pct) |>
    pivot_wider(names_from = tool, values_from = pct, values_fill = 0) |>
    as.data.frame()
  rownames(pivot) <- pivot$role
  pivot$role <- NULL
  pivot <- pivot[roles[roles %in% rownames(pivot)], , drop = FALSE]
  pivot <- pivot[, top_tools[top_tools %in% colnames(pivot)], drop = FALSE]

  plot_ly(
    z = as.matrix(pivot), x = colnames(pivot), y = rownames(pivot),
    type = "heatmap",
    colorscale = list(c(0, BG), c(0.3, "#1c3a5e"), c(0.6, "#1d5fa8"), c(1, ACCENT)),
    hovertemplate = "<b>%{y}</b><br>%{x}: %{z:.1f}%<extra></extra>",
    colorbar = list(ticksuffix = "%", outlinecolor = BORDER,
                    tickfont = list(color = MUTED), bgcolor = SURFACE)
  ) |> base_layout(height = 380,
    xaxis = list(tickangle = -35, tickfont = list(color = MUTED, size = 10)),
    yaxis = list(tickfont = list(color = TEXT, size = 10.5))
  )
}
