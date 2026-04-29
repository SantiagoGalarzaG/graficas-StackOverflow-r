# Gráfica 1 — Confianza en IA por nivel de experiencia

TRUST_COLORS_1 <- c(
  "Highly distrust"            = "#f85149",
  "Somewhat distrust"          = "#d29922",
  "Neither trust nor distrust" = "#8b949e",
  "Somewhat trust"             = "#3fb950",
  "Highly trust"               = "#58a6ff"
)
TRUST_ES_1 <- c(
  "Highly distrust"            = "Desconfío completamente",
  "Somewhat distrust"          = "Desconfío algo",
  "Neither trust nor distrust" = "Neutral",
  "Somewhat trust"             = "Confío algo",
  "Highly trust"               = "Confío completamente"
)
SENT_COLORS_1 <- c(
  "Very unfavorable" = "#f85149",
  "Unfavorable"      = "#d29922",
  "Indifferent"      = "#8b949e",
  "Favorable"        = "#3fb950",
  "Very favorable"   = "#58a6ff"
)
SENT_ES_1 <- c(
  "Very unfavorable" = "Muy desfavorable",
  "Unfavorable"      = "Desfavorable",
  "Indifferent"      = "Indiferente",
  "Favorable"        = "Favorable",
  "Very favorable"   = "Muy favorable"
)

chart1_ui <- function() {
  tagList(
    dash_meta("Gráfica 01 — Inteligencia Artificial"),
    dash_title("¿Cuánto confían los desarrolladores en la IA según su experiencia?"),
    p(class = "dash-sub", HTML(paste0(
      "La confianza en las herramientas de IA varía según los <em>años de experiencia</em>. ",
      "Quienes llevan más tiempo tienden a tener opiniones más definidas; los juniors muestran mayor apertura."
    ))),
    ctx_block(HTML(paste0(
      "<strong>¿Qué mide?</strong> El nivel de confianza declarada en herramientas de IA ",
      "cruzado con el nivel de experiencia. Cada barra suma 100 %.<br><br>",
      "<strong>Por qué importa:</strong> Si la adopción es alta pero la confianza baja, ",
      "el sector enfrenta un <em>problema de credibilidad tecnológica</em>."
    ))),
    radioButtons("c1_toggle", label = NULL,
      choices  = c("Niveles de confianza" = "trust", "Sentimiento general" = "sent"),
      selected = "trust", inline = TRUE
    ),
    plotlyOutput("plot1"),
    insight_bl(HTML(paste0(
      "<strong>Hallazgo:</strong> Los <strong>Senior y Expert</strong> tienen la mayor desconfianza ",
      "activa. Los <strong>Junior</strong> lideran en confianza positiva."
    ))),
    src_bl("Fuente: Stack Overflow Developer Survey 2025 · n=47,267 · Columnas: AIAcc, YearsCode")
  )
}

chart1_plot <- function(input, data) {
  use_trust  <- is.null(input$c1_toggle) || input$c1_toggle == "trust"
  matrix_raw <- if (use_trust) data$exp_trust_matrix else data$exp_sent_matrix
  order_raw  <- if (use_trust) data$trust_order      else data$sent_order
  colors_map <- if (use_trust) TRUST_COLORS_1        else SENT_COLORS_1
  labels_map <- if (use_trust) TRUST_ES_1            else SENT_ES_1
  col_key    <- if (use_trust) "ai_trust"            else "sentiment"

  df <- bind_rows(lapply(matrix_raw, as.data.frame))
  df$exp_es <- ifelse(!is.na(EXP_ES[df$experience]), EXP_ES[df$experience], df$experience)

  # Normalizar a 100% por grupo
  totals <- tapply(df$pct, df$exp_es, sum)
  df$pct_norm <- df$pct / totals[df$exp_es] * 100

  exp_order_es <- ifelse(!is.na(EXP_ES[unlist(data$exp_order)]),
                         EXP_ES[unlist(data$exp_order)], unlist(data$exp_order))

  fig <- plot_ly()
  for (cat in unlist(order_raw)) {
    sub    <- df[df[[col_key]] == cat, ]
    col    <- ifelse(!is.na(colors_map[cat]), colors_map[cat], MUTED)
    lbl_es <- ifelse(!is.na(labels_map[cat]), labels_map[cat], cat)
    fig <- fig |> add_trace(
      type = "bar", name = lbl_es,
      x = sub$pct_norm, y = sub$exp_es, orientation = "h",
      marker = list(color = col, opacity = 0.9),
      text   = ifelse(sub$pct_norm >= 7, paste0(round(sub$pct_norm), "%"), ""),
      textposition = "inside",
      insidetextfont = list(color = "rgba(255,255,255,0.92)", size = 10.5),
      hovertemplate = paste0("<b>%{y}</b><br>", lbl_es, ": %{x:.1f}%<extra></extra>")
    )
  }
  fig |> base_layout(height = length(unlist(data$exp_order)) * 64 + 85,
    barmode = "stack",
    xaxis = list(ticksuffix = "%", range = c(0, 100), gridcolor = BORDER,
                 title = list(text = "% de desarrolladores en ese nivel de experiencia",
                              font = list(color = MUTED))),
    yaxis = list(categoryorder = "array", categoryarray = rev(exp_order_es),
                 tickfont = list(color = TEXT, size = 11.5), gridcolor = BORDER)
  )
}
