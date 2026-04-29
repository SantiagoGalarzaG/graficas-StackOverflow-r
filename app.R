# app.R — punto de entrada: UI + server
# Toda la lógica de gráficas vive en R/chart*.R (cargados por global.R)
source("global.R")

# all_data se construye en global.R

# ── Mapa nav ────────────────────────────────────────────────────────────────────
NAV_CHOICES <- c(
  "01 — Confianza IA × exp."     = "c1",
  "02 — Lenguajes: uso vs deseo" = "c2",
  "03 — Salario por lenguaje"    = "c3",
  "04 — Exp. y adopción IA"      = "c4",
  "05 — Frameworks e IDEs"       = "c5",
  "06 — Salario por región"      = "c6",
  "07 — Popularidad vs Satisf."  = "c7",
  "08 — Educación y salario"     = "c8",
  "09 — Tecnologías amadas"      = "c9",
  "10 — Roles y condiciones"     = "c10"
)

# ══════════════════════════════════════════════════════════════════════════════
# UI
# ══════════════════════════════════════════════════════════════════════════════
ui <- fluidPage(
  title = "Stack Overflow Dev Survey 2025",
  tags$head(
    tags$link(rel = "stylesheet", href = "style.css")
  ),

  fluidRow(
    # ── Sidebar ──────────────────────────────────────────────────────────────
    column(2,
      wellPanel(
        div(class = "logo-mark", "SO"),
        p(style = paste0("font-size:13px;font-weight:700;color:", TEXT, ";margin:0"),
          "Stack Overflow"),
        p(style = paste0("font-size:11px;color:", MUTED, ";margin-bottom:12px"),
          "Developer Survey 2025"),
        tags$hr(),
        radioButtons("nav", label = NULL, choices = NAV_CHOICES, selected = "c1"),
        tags$hr(),
        p(style = paste0("font-size:11px;color:", MUTED),
          "n = 47,267 devs · Survey 2025")
      )
    ),

    # ── Contenido principal ───────────────────────────────────────────────────
    column(10,
      div(style = "padding:24px 0 6px",
        div(class = "dash-meta", "Stack Overflow Developer Survey 2025"),
        h1(style = paste0("font-size:26px;font-weight:800;color:", TEXT,
                          ";margin:0;line-height:1.2"),
           "El estado del desarrollo de software"),
        p(style = paste0("font-size:14px;color:", MUTED, ";margin-top:6px"),
          HTML(paste0("Análisis de <strong style='color:", TEXT,
                      "'>47,267 desarrolladores profesionales</strong> en todo el mundo.")))
      ),
      tags$hr(),
      uiOutput("chart_ui")
    )
  )
)

# ══════════════════════════════════════════════════════════════════════════════
# SERVER
# ══════════════════════════════════════════════════════════════════════════════
server <- function(input, output, session) {

  # ── Registrar todos los outputs de gráficas ───────────────────────────────
  output$plot1  <- renderPlotly({ chart1_plot(input,  all_data$chart1)  })
  output$plot2  <- renderPlotly({ chart2_plot(input,  all_data$chart2)  })
  output$plot3  <- renderPlotly({ chart3_plot(input,  all_data$chart3)  })
  output$plot4  <- renderPlotly({ chart4_plot(input,  all_data$chart4)  })
  output$plot5  <- renderPlotly({ chart5_plot(input,  all_data$chart5)  })
  output$plot6  <- renderPlotly({ chart6_plot(input,  all_data$chart6)  })
  output$plot7  <- renderPlotly({ chart7_plot(input,  all_data$chart7)  })
  output$plot8  <- renderPlotly({ chart8_plot(input,  all_data$chart8)  })
  output$plot9  <- renderPlotly({ chart9_plot(input,  all_data$chart9)  })
  output$plot10 <- renderPlotly({ chart10_plot(input, all_data$chart10) })

  # ── Enrutador de UI: delega en la función *_ui() del módulo ──────────────
  output$chart_ui <- renderUI({
    switch(input$nav,
      c1  = chart1_ui(),
      c2  = chart2_ui(),
      c3  = chart3_ui(),
      c4  = chart4_ui(),
      c5  = chart5_ui(),
      c6  = chart6_ui(),
      c7  = chart7_ui(),
      c8  = chart8_ui(),
      c9  = chart9_ui(),
      c10 = chart10_ui()
    )
  })
}

shinyApp(ui, server)
