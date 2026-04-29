# Stack Overflow Developer Survey 2025 — Dashboard R / Shiny

Dashboard web interactivo construido con **Shiny + Plotly (R)** que analiza la Encuesta de Desarrolladores de Stack Overflow 2025 con 10 visualizaciones interactivas.

---

## Descripción

Aplicación Shiny que presenta 10 gráficas sobre el estado del desarrollo de software en 2025: salarios, lenguajes, herramientas, adopción de IA y brechas regionales. Cada módulo incluye controles de filtrado (sliders, checkboxes), tooltips interactivos (Plotly) y bloques de contexto que comunican el hallazgo principal.

---

## Dataset

- **Fuente**: Stack Overflow Developer Survey 2025
- **URL**: https://survey.stackoverflow.co/2025/
- **Descripción**: Encuesta anual a 47.267 desarrolladores profesionales en todo el mundo. Recoge datos sobre lenguajes, herramientas, salarios, experiencia, educación, satisfacción laboral y uso de IA. Variables numéricas (salario, años de experiencia), categóricas (rol, país, educación) y ordinales (frecuencia de uso de IA, nivel de confianza).

---

## Hallazgos Principales

1. **La IA divide generaciones**: Los juniors (0–4 años) confían más en las herramientas de IA y las adoptan con mayor frecuencia. Los devs Expert (20+ años) tienen la mayor desconfianza activa — posiblemente por haber vivido ciclos anteriores de "hype" tecnológico donde las promesas superaron los resultados.

2. **Momentum de lenguajes**: JavaScript y Python son los más usados, pero muestran brechas *negativas* (más gente los usa de la que los desearía seguir usando). Rust y Go tienen brechas positivas constantes: hay más demanda que oferta de experiencia.

3. **Paradoja salarial del lenguaje popular**: Go, Rust y Scala lideran en salarios medianos (~$120k–$130k/año). JavaScript y PHP — los más usados — están en el extremo inferior: el exceso de oferta deprime el salario aunque la demanda de plazas sea alta.

4. **Los juniors lideran en uso diario de IA**: Casi el 45 % de los devs Junior usa herramientas de IA a diario. En el extremo opuesto, los Expert tienen la tasa más alta de rechazo activo ("no la usaré"). El comportamiento real confirma el patrón de actitudes de la Gráfica 1.

5. **Ecosistemas de herramientas completamente separados**: VS Code es el único IDE verdaderamente transversal (>70 % en todos los roles). React domina front-end y full-stack pero es casi invisible en Data/ML; Jupyter Notebook es omnipresente en Data/ML y prácticamente inexistente en los demás roles.

6. **Brecha salarial LATAM es estructural**: Un desarrollador mediano en América Latina gana ~$35k/año frente a ~$140k/año en EE.UU. — casi 4 veces menos. La brecha frente a Europa Occidental supera el 56 %. Dentro de LATAM, la dispersión salarial es baja: hay pocas oportunidades de salario excepcional.

7. **VS Code es la herramienta estrella**: Es el único IDE en el cuadrante "popular Y satisfactorio" del scatter Popularidad vs. Satisfacción. Algunos IDEs corporativos caen en el cuadrante "popular pero insatisfecho", lo que sugiere uso por obligación, no por elección.

8. **El título importa, pero no de forma lineal**: El doctorado tiene la mediana salarial más alta, pero el salto de máster a doctorado es modesto. Los autodidactas con experiencia práctica superan en mediana a quienes no terminaron la universidad, lo que indica que las habilidades concretas tienen un retorno real independiente del título.

9. **Rust lidera en admiración; TypeScript tiene el mayor momentum**: Rust encabeza el ranking de admiración por quinto año consecutivo entre quienes lo usan. Python domina en deseo absoluto de uso. TypeScript combina alta admiración con alto deseo y momentum positivo: es la tecnología con mayor viento a favor del ecosistema web.

10. **Los Arquitectos Expert maximizan el salario; Data/ML y Full-stack lideran en IA**: En el mapa de burbujas Experiencia × Salario, los Arquitectos con 20+ años ocupan la esquina superior derecha. Los roles con mayor adopción diaria de IA (anillos más visibles) son Data/ML y Full-stack, donde la IA está integrada al flujo de trabajo, no solo como herramienta ocasional.

---

## Visualizaciones Implementadas

| #   | Título                                   | Tipo                           | Control interactivo            |
| --- | ---------------------------------------- | ------------------------------ | ------------------------------ |
| 1   | Confianza en IA por nivel de experiencia | Barras 100 % apiladas          | Tooltips interactivos (Plotly) |
| 2   | Lenguajes usados vs deseados             | Gráfico mariposa               | Slider top-N lenguajes (5–25)  |
| 3   | Salario por lenguaje                     | Box plot (P10/P25/P50/P75/P90) | Slider top-N lenguajes         |
| 4   | Experiencia y adopción de IA             | Barras apiladas                | Tooltips interactivos          |
| 5   | Frameworks e IDEs por rol                | Heatmap                        | Tooltips por celda             |
| 6   | Salario por región — brecha LATAM        | Barras con bandas IQR          | Checkboxes de regiones         |
| 7   | Popularidad vs Satisfacción por IDE      | Scatter con cuadrantes         | Tooltips por IDE               |
| 8   | Educación y salario                      | Box plot                       | Tooltips detallados            |
| 9   | Tecnologías más amadas y deseadas        | Scatter momentum               | Tooltips por tecnología        |
| 10  | Rol × Experiencia: perfiles              | Bubble chart                   | Tooltips por arquetipo         |

---

## Tecnologías Utilizadas

- **Framework**: Shiny (R)
- **Lenguaje**: R
- **Bibliotecas**: shiny, plotly, jsonlite, dplyr, tidyr

---

## Instalación y Ejecución Local

### Requisitos Previos

- R >= 4.1
- RStudio (recomendado)

### Instrucciones

```r
# Instalar paquetes requeridos
install.packages(c("shiny", "plotly", "jsonlite", "dplyr", "tidyr"))

# Clonar el repositorio y establecer el directorio de trabajo
setwd("r_shinyapps")

# Ejecutar la aplicación
shiny::runApp()
# o con puerto explícito:
shiny::runApp(port = 3838)
```

También: abrir `app.R` en RStudio → botón **Run App**.

---

## Estructura del proyecto

```
r_shinyapps/
├── app.R           ← Punto de entrada: UI + server
├── global.R        ← Constantes de color, base_layout(), helpers, carga de datos
├── R/
│   ├── data_loader.R
│   ├── chart1_ai_trust.R … chart10_clustering.R
├── data/
│   └── survey_clean.csv
├── www/
│   └── style.css
└── README.md
```

---

## Despliegue

- **URL en producción**: https://deyvidgalarza.shinyapps.io/r_shinyapps_StackOverflow/

---

## Autores

- Deyvid Santiago Galarza Gonzalez
- Jean Paul Solano Hernandez