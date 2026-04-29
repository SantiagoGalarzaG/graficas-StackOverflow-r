# data_loader.R — Lee survey_clean.csv y produce los 10 datasets para las gráficas.
#
# Retorna una lista nombrada con la misma estructura anidada que
# jsonlite::fromJSON(..., simplifyVector = FALSE) produciría desde los JSON,
# de modo que los módulos chart*_plot() funcionen sin cambios.
#
# Uso:
#   source("R/data_loader.R")
#   all_data <- build_all_data()

CSV_PATH <- normalizePath(
  file.path(getwd(), "data", "survey_clean.csv"),
  mustWork = FALSE
)

# ── Constantes ─────────────────────────────────────────────────────────────────
.EXP_ORDER <- c(
  "Junior (0-4 yrs)", "Mid (5-9 yrs)", "Senior (10-19 yrs)", "Expert (20+ yrs)"
)
.AI_ORDER <- c(
  "No — won't use", "No — plan soon",
  "Monthly/rarely", "Weekly", "Daily"
)
.TRUST_ORDER <- c(
  "Highly distrust", "Somewhat distrust",
  "Neither trust nor distrust", "Somewhat trust", "Highly trust"
)
.SENT_ORDER <- c(
  "Very unfavorable", "Unfavorable", "Indifferent", "Favorable", "Very favorable"
)
.ED_ORDER <- c(
  "Primary school", "Secondary school", "Some college",
  "Associate degree", "Bachelor's degree", "Master's degree", "Professional/PhD"
)
.TOP_ROLES <- c(
  "Full-stack", "Back-end", "Front-end", "Mobile", "Data/ML",
  "DevOps", "Architect", "Data Engineer", "Student", "Desktop/Enterprise"
)
.CLUSTER_ROLES <- c(
  "Full-stack", "Back-end", "Front-end", "Mobile", "Data/ML",
  "DevOps", "Architect", "Data Engineer", "Student"
)
.REGION_ORDER <- c(
  "América del Norte", "Europa Occidental", "Asia Oriental y Pacífico",
  "Medio Oriente", "Europa del Este", "Asia del Sur",
  "América Latina", "África Subsahariana"
)
.LATAM_REGIONS <- "América Latina"

# Mapa dev_type del CSV a roles canónicos
.DEV_TYPE_MAP <- c(
  "Full-stack"                     = "Full-stack",
  "Back-end"                       = "Back-end",
  "Front-end"                      = "Front-end",
  "Mobile"                         = "Mobile",
  "Data/ML"                        = "Data/ML",
  "Data scientist"                 = "Data/ML",
  "AI/ML engineer"                 = "Data/ML",
  "Applied scientist"              = "Data/ML",
  "DevOps"                         = "DevOps",
  "DevOps engineer or professiona" = "DevOps",
  "Architect"                      = "Architect",
  "Data Engineer"                  = "Data Engineer",
  "Data engineer"                  = "Data Engineer",
  "Student"                        = "Student",
  "Desktop/Enterprise"             = "Desktop/Enterprise"
)

.REGION_MAP <- c(
  "United States of America"                              = "América del Norte",
  "Canada"                                               = "América del Norte",
  "Brazil"                                               = "América Latina",
  "Mexico"                                               = "América Latina",
  "Argentina"                                            = "América Latina",
  "Colombia"                                             = "América Latina",
  "Chile"                                                = "América Latina",
  "Peru"                                                 = "América Latina",
  "Venezuela, Bolivarian Republic of..."                 = "América Latina",
  "Ecuador"                                              = "América Latina",
  "Uruguay"                                              = "América Latina",
  "Costa Rica"                                           = "América Latina",
  "Guatemala"                                            = "América Latina",
  "Dominican Republic"                                   = "América Latina",
  "Panama"                                               = "América Latina",
  "Bolivia"                                              = "América Latina",
  "Paraguay"                                             = "América Latina",
  "El Salvador"                                          = "América Latina",
  "Honduras"                                             = "América Latina",
  "Nicaragua"                                            = "América Latina",
  "Cuba"                                                 = "América Latina",
  "Germany"                                              = "Europa Occidental",
  "France"                                               = "Europa Occidental",
  "United Kingdom of Great Britain and Northern Ireland" = "Europa Occidental",
  "Netherlands"                                          = "Europa Occidental",
  "Sweden"                                               = "Europa Occidental",
  "Switzerland"                                          = "Europa Occidental",
  "Norway"                                               = "Europa Occidental",
  "Denmark"                                              = "Europa Occidental",
  "Belgium"                                              = "Europa Occidental",
  "Austria"                                              = "Europa Occidental",
  "Ireland"                                              = "Europa Occidental",
  "Finland"                                              = "Europa Occidental",
  "Spain"                                                = "Europa Occidental",
  "Italy"                                                = "Europa Occidental",
  "Portugal"                                             = "Europa Occidental",
  "Greece"                                               = "Europa Occidental",
  "Luxembourg"                                           = "Europa Occidental",
  "Ukraine"                                              = "Europa del Este",
  "Poland"                                               = "Europa del Este",
  "Czech Republic"                                       = "Europa del Este",
  "Hungary"                                              = "Europa del Este",
  "Romania"                                              = "Europa del Este",
  "Serbia"                                               = "Europa del Este",
  "Bulgaria"                                             = "Europa del Este",
  "Slovakia"                                             = "Europa del Este",
  "Croatia"                                              = "Europa del Este",
  "Lithuania"                                            = "Europa del Este",
  "Latvia"                                               = "Europa del Este",
  "Estonia"                                              = "Europa del Este",
  "Russian Federation"                                   = "Europa del Este",
  "Belarus"                                              = "Europa del Este",
  "Slovenia"                                             = "Europa del Este",
  "North Macedonia"                                      = "Europa del Este",
  "Albania"                                              = "Europa del Este",
  "Bosnia and Herzegovina"                               = "Europa del Este",
  "Montenegro"                                           = "Europa del Este",
  "Kosovo"                                               = "Europa del Este",
  "Moldova, Republic of"                                 = "Europa del Este",
  "Israel"                                               = "Medio Oriente",
  "Turkey"                                               = "Medio Oriente",
  "United Arab Emirates"                                 = "Medio Oriente",
  "Saudi Arabia"                                         = "Medio Oriente",
  "Iran, Islamic Republic of..."                         = "Medio Oriente",
  "Jordan"                                               = "Medio Oriente",
  "Lebanon"                                              = "Medio Oriente",
  "Iraq"                                                 = "Medio Oriente",
  "Kuwait"                                               = "Medio Oriente",
  "Qatar"                                                = "Medio Oriente",
  "Bahrain"                                              = "Medio Oriente",
  "Oman"                                                 = "Medio Oriente",
  "Palestinian Territories"                              = "Medio Oriente",
  "Yemen"                                                = "Medio Oriente",
  "Syrian Arab Republic"                                 = "Medio Oriente",
  "Egypt"                                                = "Medio Oriente",
  "Morocco"                                              = "Medio Oriente",
  "Tunisia"                                              = "Medio Oriente",
  "Algeria"                                              = "Medio Oriente",
  "Libya"                                                = "Medio Oriente",
  "Sudan"                                                = "Medio Oriente",
  "India"                                                = "Asia del Sur",
  "Pakistan"                                             = "Asia del Sur",
  "Bangladesh"                                           = "Asia del Sur",
  "Sri Lanka"                                            = "Asia del Sur",
  "Nepal"                                                = "Asia del Sur",
  "Afghanistan"                                          = "Asia del Sur",
  "China"                                                = "Asia Oriental y Pacífico",
  "Japan"                                                = "Asia Oriental y Pacífico",
  "South Korea"                                          = "Asia Oriental y Pacífico",
  "Australia"                                            = "Asia Oriental y Pacífico",
  "New Zealand"                                          = "Asia Oriental y Pacífico",
  "Singapore"                                            = "Asia Oriental y Pacífico",
  "Indonesia"                                            = "Asia Oriental y Pacífico",
  "Viet Nam"                                             = "Asia Oriental y Pacífico",
  "Thailand"                                             = "Asia Oriental y Pacífico",
  "Philippines"                                          = "Asia Oriental y Pacífico",
  "Malaysia"                                             = "Asia Oriental y Pacífico",
  "Taiwan"                                               = "Asia Oriental y Pacífico",
  "Hong Kong (S.A.R.)"                                   = "Asia Oriental y Pacífico",
  "Myanmar"                                              = "Asia Oriental y Pacífico",
  "Cambodia"                                             = "Asia Oriental y Pacífico",
  "Mongolia"                                             = "Asia Oriental y Pacífico",
  "Kazakhstan"                                           = "Asia Oriental y Pacífico",
  "Uzbekistan"                                           = "Asia Oriental y Pacífico",
  "Nigeria"                                              = "África Subsahariana",
  "South Africa"                                         = "África Subsahariana",
  "Kenya"                                                = "África Subsahariana",
  "Ghana"                                                = "África Subsahariana",
  "Ethiopia"                                             = "África Subsahariana",
  "Tanzania, United Republic of"                         = "África Subsahariana",
  "Uganda"                                               = "África Subsahariana",
  "Zimbabwe"                                             = "África Subsahariana",
  "Cameroon"                                             = "África Subsahariana",
  "Senegal"                                              = "África Subsahariana",
  "Rwanda"                                               = "África Subsahariana",
  "Côte d'Ivoire"                                  = "África Subsahariana",
  "Angola"                                               = "África Subsahariana",
  "Mozambique"                                           = "África Subsahariana",
  "Zambia"                                               = "África Subsahariana",
  "Namibia"                                              = "África Subsahariana"
)


# ── Helpers ─────────────────────────────────────────────────────────────────────

# Percentiles con interpolación lineal (equivalente a numpy/pandas)
pctiles <- function(vals, qs = c(10, 25, 50, 75, 90)) {
  vals <- vals[!is.na(vals)]
  if (length(vals) == 0) {
    out <- as.list(setNames(rep(0, length(qs)), paste0("p", qs)))
    return(out)
  }
  s <- sort(vals)
  n <- length(s)
  out <- list()
  for (q in qs) {
    idx <- q / 100 * (n - 1)   # 0-based index
    lo  <- floor(idx) + 1L      # 1-based
    hi  <- min(floor(idx) + 2L, n)
    frac <- idx - floor(idx)
    out[[paste0("p", q)]] <- s[lo] + frac * (s[hi] - s[lo])
  }
  out
}

# Explota una columna multi-valor separada por ";"
# Devuelve un data.frame con columna "id" (índice de fila original) y "value"
.explode_col <- function(df, col) {
  rows_with_val <- which(!is.na(df[[col]]) & nchar(df[[col]]) > 0)
  if (length(rows_with_val) == 0) return(data.frame(id = integer(0), value = character(0)))
  lst <- strsplit(df[[col]][rows_with_val], ";", fixed = TRUE)
  lens <- lengths(lst)
  data.frame(
    id    = rep(rows_with_val, lens),
    value = trimws(unlist(lst, use.names = FALSE)),
    stringsAsFactors = FALSE
  )
}

# Convierte un data.frame en lista de listas (para que los módulos chart*_plot acccedan
# los campos por nombre, igual que fromJSON(..., simplifyVector=FALSE))
.df_to_list_of_lists <- function(df) {
  lapply(seq_len(nrow(df)), function(i) as.list(df[i, ]))
}

# Cuenta ocurrencias de cada valor en un vector
.counts_vec <- function(v) {
  v <- v[!is.na(v) & nchar(v) > 0]
  tbl <- table(v)
  setNames(as.integer(tbl), names(tbl))
}


# ══════════════════════════════════════════════════════════════════════════════
# build_all_data()
# ══════════════════════════════════════════════════════════════════════════════

build_all_data <- function(csv_path = CSV_PATH) {

  df <- read.csv(csv_path, stringsAsFactors = FALSE, encoding = "UTF-8",
                 na.strings = c("", "NA"))

  # Columnas de texto: NA -> ""
  str_cols <- c("education", "employment", "experience_level", "dev_type",
                "org_size", "remote_work", "country", "langs_used", "langs_wanted",
                "langs_admired", "frameworks_used", "frameworks_wanted",
                "dev_envs", "ai_models", "ai_usage", "ai_usage_raw",
                "ai_sentiment", "ai_trust", "ai_threat")
  for (col in str_cols) {
    if (col %in% names(df)) {
      df[[col]][is.na(df[[col]])] <- ""
    }
  }

  # Columnas numéricas
  df$salary_yearly    <- suppressWarnings(as.numeric(df$salary_yearly))
  df$job_satisfaction <- suppressWarnings(as.numeric(df$job_satisfaction))
  df$years_coding     <- suppressWarnings(as.numeric(df$years_coding))

  # Mapear dev_type a roles canónicos
  df$role <- .DEV_TYPE_MAP[df$dev_type]
  df$role[is.na(df$role)] <- ""

  total_respondents <- nrow(df)

  list(
    chart1_ai_trust       = .build_chart1(df),
    chart2_language_gap   = .build_chart2(df),
    chart3_salary_lang    = .build_chart3(df),
    chart4_experience_ai  = .build_chart4(df),
    chart5_roles_heatmap  = .build_chart5(df),
    chart6_regions        = .build_chart6(df),
    chart7_satisfaction   = .build_chart7(df, total_respondents),
    chart8_education_salary = .build_chart8(df),
    chart9_loved_wanted   = .build_chart9(df, total_respondents),
    chart10_clustering    = .build_chart10(df)
  )
}


# ── Chart 1: AI Trust × Experiencia ───────────────────────────────────────────

.build_chart1 <- function(df) {

  # trust_matrix: ai_usage × ai_trust
  mask_t <- nchar(df$ai_usage) > 0 & nchar(df$ai_trust) > 0
  sub_t  <- df[mask_t, ]
  ct_t   <- table(sub_t$ai_usage, sub_t$ai_trust)
  grp_tot_t <- rowSums(ct_t)

  trust_matrix <- list()
  for (u in .AI_ORDER) {
    tot <- if (u %in% names(grp_tot_t)) grp_tot_t[u] else 0L
    for (t in .TRUST_ORDER) {
      n <- if (u %in% rownames(ct_t) && t %in% colnames(ct_t)) ct_t[u, t] else 0L
      trust_matrix <- c(trust_matrix, list(list(
        ai_usage = u, ai_trust = t,
        count = as.integer(n),
        pct   = if (tot > 0) round(n / tot * 100, 1) else 0
      )))
    }
  }

  # sent_matrix: ai_usage × ai_sentiment
  mask_s <- nchar(df$ai_usage) > 0 & nchar(df$ai_sentiment) > 0
  sub_s  <- df[mask_s, ]
  ct_s   <- table(sub_s$ai_usage, sub_s$ai_sentiment)
  grp_tot_s <- rowSums(ct_s)

  sent_matrix <- list()
  for (u in .AI_ORDER) {
    tot <- if (u %in% names(grp_tot_s)) grp_tot_s[u] else 0L
    for (s in .SENT_ORDER) {
      n <- if (u %in% rownames(ct_s) && s %in% colnames(ct_s)) ct_s[u, s] else 0L
      sent_matrix <- c(sent_matrix, list(list(
        ai_usage  = u, sentiment = s,
        count = as.integer(n),
        pct   = if (tot > 0) round(n / tot * 100, 1) else 0
      )))
    }
  }

  # exp_trust_matrix: experience_level × ai_trust
  mask_et <- nchar(df$experience_level) > 0 & nchar(df$ai_trust) > 0
  sub_et  <- df[mask_et, ]
  ct_et   <- table(sub_et$experience_level, sub_et$ai_trust)
  grp_tot_et <- rowSums(ct_et)

  exp_trust_matrix <- list()
  for (exp in .EXP_ORDER) {
    tot <- if (exp %in% names(grp_tot_et)) grp_tot_et[exp] else 0L
    for (t in .TRUST_ORDER) {
      n <- if (exp %in% rownames(ct_et) && t %in% colnames(ct_et)) ct_et[exp, t] else 0L
      exp_trust_matrix <- c(exp_trust_matrix, list(list(
        experience = exp, ai_trust = t,
        count = as.integer(n),
        pct   = if (tot > 0) round(n / tot * 100, 1) else 0
      )))
    }
  }

  # exp_sent_matrix: experience_level × ai_sentiment
  mask_es <- nchar(df$experience_level) > 0 & nchar(df$ai_sentiment) > 0
  sub_es  <- df[mask_es, ]
  ct_es   <- table(sub_es$experience_level, sub_es$ai_sentiment)
  grp_tot_es <- rowSums(ct_es)

  exp_sent_matrix <- list()
  for (exp in .EXP_ORDER) {
    tot <- if (exp %in% names(grp_tot_es)) grp_tot_es[exp] else 0L
    for (s in .SENT_ORDER) {
      n <- if (exp %in% rownames(ct_es) && s %in% colnames(ct_es)) ct_es[exp, s] else 0L
      exp_sent_matrix <- c(exp_sent_matrix, list(list(
        experience = exp, sentiment = s,
        count = as.integer(n),
        pct   = if (tot > 0) round(n / tot * 100, 1) else 0
      )))
    }
  }

  list(
    trust_matrix     = trust_matrix,
    sent_matrix      = sent_matrix,
    ai_usage_order   = as.list(.AI_ORDER),
    trust_order      = as.list(.TRUST_ORDER),
    sent_order       = as.list(.SENT_ORDER),
    exp_trust_matrix = exp_trust_matrix,
    exp_sent_matrix  = exp_sent_matrix,
    exp_order        = as.list(.EXP_ORDER)
  )
}


# ── Chart 2: Language gap ──────────────────────────────────────────────────────

.build_chart2 <- function(df) {
  n_with_lang <- sum(nchar(df$langs_used) > 0, na.rm = TRUE)

  have_exp <- .explode_col(df, "langs_used")
  want_exp <- .explode_col(df, "langs_wanted")

  have_cnt <- .counts_vec(have_exp$value)
  want_cnt <- .counts_vec(want_exp$value)

  all_langs <- union(names(have_cnt), names(want_cnt))
  scores    <- vapply(all_langs, function(l)
    (if (!is.na(have_cnt[l])) have_cnt[l] else 0L) +
    (if (!is.na(want_cnt[l])) want_cnt[l] else 0L),
    integer(1))

  top25 <- names(sort(scores, decreasing = TRUE))[seq_len(min(25, length(scores)))]

  lang_data <- lapply(top25, function(l) {
    h <- if (!is.na(have_cnt[l])) as.integer(have_cnt[l]) else 0L
    w <- if (!is.na(want_cnt[l])) as.integer(want_cnt[l]) else 0L
    list(
      language    = l,
      have_count  = h,
      want_count  = w,
      have_pct    = round(h / n_with_lang * 100, 1),
      want_pct    = round(w / n_with_lang * 100, 1),
      gap         = as.integer(w - h)
    )
  })
  lang_data <- lang_data[order(vapply(lang_data, `[[`, integer(1), "have_count"),
                               decreasing = TRUE)]

  list(languages = lang_data, total = n_with_lang)
}


# ── Chart 3: Salary by language ────────────────────────────────────────────────

.build_chart3 <- function(df) {
  sal_df <- df[!is.na(df$salary_yearly) &
               df$salary_yearly > 0 &
               df$salary_yearly < 5e6 &
               nchar(df$langs_used) > 0, ]

  lang_exp <- .explode_col(sal_df, "langs_used")
  lang_exp <- lang_exp[nchar(lang_exp$value) > 0, ]

  # Contar usuarios por lenguaje
  lang_counts <- .counts_vec(lang_exp$value)
  top18 <- names(sort(lang_counts, decreasing = TRUE))[seq_len(min(18, length(lang_counts)))]

  sal_data <- lapply(top18, function(l) {
    idx  <- lang_exp$id[lang_exp$value == l]
    vals <- sal_df$salary_yearly[idx]
    n    <- length(vals)
    if (n < 30) return(NULL)
    p <- pctiles(vals, c(10, 25, 50, 75, 90))
    list(
      language = l, n = as.integer(n),
      p10 = round(p$p10), p25 = round(p$p25),
      p50 = round(p$p50), p75 = round(p$p75),
      p90 = round(p$p90), mean = round(mean(vals))
    )
  })
  sal_data <- Filter(Negate(is.null), sal_data)
  sal_data <- sal_data[order(vapply(sal_data, `[[`, numeric(1), "p50"), decreasing = TRUE)]

  list(data = sal_data)
}


# ── Chart 4: Experience × AI usage ────────────────────────────────────────────

.build_chart4 <- function(df) {
  mask <- nchar(df$experience_level) > 0 & nchar(df$ai_usage) > 0
  sub  <- df[mask, ]

  ct <- table(sub$experience_level, sub$ai_usage)
  grp_tot <- rowSums(ct)

  data <- list()
  for (exp in .EXP_ORDER) {
    tot <- if (exp %in% names(grp_tot)) grp_tot[exp] else 0L
    for (ai in .AI_ORDER) {
      n <- if (exp %in% rownames(ct) && ai %in% colnames(ct)) ct[exp, ai] else 0L
      data <- c(data, list(list(
        experience = exp, ai_usage = ai,
        count = as.integer(n),
        pct   = if (tot > 0) round(n / tot * 100, 1) else 0
      )))
    }
  }

  list(
    data      = data,
    exp_order = as.list(.EXP_ORDER),
    ai_order  = as.list(.AI_ORDER)
  )
}


# ── Chart 5: Roles heatmap ─────────────────────────────────────────────────────

.build_chart5 <- function(df) {
  role_df <- df[df$role %in% .TOP_ROLES, ]

  # Top frameworks y IDEs globales
  fw_exp  <- .explode_col(role_df, "frameworks_used")
  ide_exp <- .explode_col(role_df, "dev_envs")

  fw_exp  <- fw_exp[nchar(fw_exp$value) > 0, ]
  ide_exp <- ide_exp[nchar(ide_exp$value) > 0, ]

  fw_counts  <- .counts_vec(fw_exp$value)
  ide_counts <- .counts_vec(ide_exp$value)

  TOP_FRAMEWORKS <- names(sort(fw_counts,  decreasing = TRUE))[seq_len(min(12, length(fw_counts)))]
  TOP_IDES       <- names(sort(ide_counts, decreasing = TRUE))[seq_len(min(10, length(ide_counts)))]

  # Totales por rol
  role_totals <- table(role_df$role)

  # Frameworks
  fw_exp_filtered <- fw_exp[fw_exp$value %in% TOP_FRAMEWORKS, ]
  fw_exp_filtered$role <- role_df$role[fw_exp_filtered$id]
  fw_ct <- table(fw_exp_filtered$role, fw_exp_filtered$value)

  fw_cells <- list()
  for (role in .TOP_ROLES) {
    tot <- if (role %in% names(role_totals)) as.integer(role_totals[role]) else 0L
    if (tot == 0) next
    for (fw in TOP_FRAMEWORKS) {
      n <- if (role %in% rownames(fw_ct) && fw %in% colnames(fw_ct)) as.integer(fw_ct[role, fw]) else 0L
      fw_cells <- c(fw_cells, list(list(
        role = role, tool = fw, count = n,
        pct  = round(n / tot * 100, 1)
      )))
    }
  }

  # IDEs
  ide_exp_filtered <- ide_exp[ide_exp$value %in% TOP_IDES, ]
  ide_exp_filtered$role <- role_df$role[ide_exp_filtered$id]
  ide_ct <- table(ide_exp_filtered$role, ide_exp_filtered$value)

  ide_cells <- list()
  for (role in .TOP_ROLES) {
    tot <- if (role %in% names(role_totals)) as.integer(role_totals[role]) else 0L
    if (tot == 0) next
    for (ide in TOP_IDES) {
      n <- if (role %in% rownames(ide_ct) && ide %in% colnames(ide_ct)) as.integer(ide_ct[role, ide]) else 0L
      ide_cells <- c(ide_cells, list(list(
        role = role, tool = ide, count = n,
        pct  = round(n / tot * 100, 1)
      )))
    }
  }

  list(
    frameworks     = fw_cells,
    ides           = ide_cells,
    roles          = as.list(.TOP_ROLES),
    top_frameworks = as.list(TOP_FRAMEWORKS),
    top_ides       = as.list(TOP_IDES)
  )
}


# ── Chart 6: Salary by region ──────────────────────────────────────────────────

.build_chart6 <- function(df) {
  sal_df <- df[!is.na(df$salary_yearly) &
               df$salary_yearly > 5000 &
               df$salary_yearly < 800000 &
               nchar(df$country) > 0, ]

  sal_df$region <- .REGION_MAP[sal_df$country]
  sal_df <- sal_df[!is.na(sal_df$region), ]

  regions_data <- list()
  for (reg in .REGION_ORDER) {
    reg_df <- sal_df[sal_df$region == reg, ]
    vals   <- reg_df$salary_yearly
    if (length(vals) < 20) next

    p <- pctiles(vals, c(10, 25, 50, 75, 90))

    # Países con ≥15 obs
    ctry_list <- list()
    ctry_tbl  <- table(reg_df$country)
    for (cname in names(ctry_tbl)) {
      cvals <- reg_df$salary_yearly[reg_df$country == cname]
      if (length(cvals) < 15) next
      cp <- pctiles(cvals, c(25, 50, 75))
      ctry_list <- c(ctry_list, list(list(
        country = cname, n = as.integer(length(cvals)),
        median  = round(cp$p50), p25 = round(cp$p25), p75 = round(cp$p75)
      )))
    }
    ctry_list <- ctry_list[order(
      vapply(ctry_list, `[[`, numeric(1), "median"), decreasing = TRUE
    )]

    regions_data <- c(regions_data, list(list(
      region   = reg,
      n        = as.integer(length(vals)),
      p10      = round(p$p10), p25 = round(p$p25),
      p50      = round(p$p50), p75 = round(p$p75),
      p90      = round(p$p90), mean = round(mean(vals)),
      is_latam = reg %in% .LATAM_REGIONS,
      countries = ctry_list
    )))
  }

  all_vals     <- sal_df$salary_yearly
  global_med   <- if (length(all_vals)) round(median(all_vals)) else 0L
  latam_med    <- 0L; nafta_med <- 0L; eu_med <- 0L
  for (rd in regions_data) {
    if (rd$region == "América Latina")    latam_med <- rd$p50
    if (rd$region == "América del Norte") nafta_med <- rd$p50
    if (rd$region == "Europa Occidental")      eu_med    <- rd$p50
  }

  list(
    regions       = regions_data,
    global_median = global_med,
    latam_median  = latam_med,
    nafta_median  = nafta_med,
    eu_median     = eu_med,
    region_order  = as.list(.REGION_ORDER)
  )
}


# ── Chart 7: IDE popularity × satisfaction ────────────────────────────────────

.build_chart7 <- function(df, total_respondents) {
  sat_df <- df[!is.na(df$job_satisfaction) & nchar(df$dev_envs) > 0, ]

  ide_exp <- .explode_col(sat_df, "dev_envs")
  ide_exp <- ide_exp[nchar(ide_exp$value) > 0, ]
  ide_exp$sat  <- sat_df$job_satisfaction[ide_exp$id]
  ide_exp$role <- sat_df$role[ide_exp$id]

  ide_names <- unique(ide_exp$value)
  ide_data  <- list()

  for (ide in ide_names) {
    grp <- ide_exp[ide_exp$value == ide, ]
    n   <- nrow(grp)
    if (n < 100) next
    sats <- grp$sat

    # Roles
    role_grp <- grp[grp$role %in% .TOP_ROLES, ]
    role_tbl <- sort(table(role_grp$role), decreasing = TRUE)
    role_tot <- sum(role_tbl)
    top_roles <- lapply(names(role_tbl)[seq_len(min(4, length(role_tbl)))], function(r) {
      list(role = r, pct = round(role_tbl[r] / role_tot * 100, 1))
    })
    dominant <- if (length(role_tbl) > 0) names(role_tbl)[1] else "Other"

    p <- pctiles(sats, c(25, 75))
    ide_data <- c(ide_data, list(list(
      tool          = ide,
      n             = as.integer(n),
      usage_pct     = round(n / total_respondents * 100, 1),
      mean_sat      = round(mean(sats), 2),
      median_sat    = round(median(sats), 1),
      p25           = round(p$p25, 1),
      p75           = round(p$p75, 1),
      top_roles     = top_roles,
      dominant_role = dominant
    )))
  }

  ide_data <- ide_data[order(
    vapply(ide_data, `[[`, numeric(1), "mean_sat"), decreasing = TRUE
  )]

  list(data = ide_data)
}


# ── Chart 8: Education × salary ───────────────────────────────────────────────

.build_chart8 <- function(df) {
  sal_df <- df[!is.na(df$salary_yearly) &
               df$salary_yearly > 5000 &
               df$salary_yearly < 1e6 &
               df$education %in% .ED_ORDER, ]

  ed_data <- list()
  for (ed in .ED_ORDER) {
    vals <- sal_df$salary_yearly[sal_df$education == ed]
    if (length(vals) < 10) next
    p <- pctiles(vals, c(10, 25, 50, 75, 90))
    ed_data <- c(ed_data, list(list(
      education = ed, n = as.integer(length(vals)),
      p10 = round(p$p10), p25 = round(p$p25),
      p50 = round(p$p50), p75 = round(p$p75),
      p90 = round(p$p90), mean = round(mean(vals))
    )))
  }

  list(data = ed_data, order = as.list(.ED_ORDER))
}


# ── Chart 9: Admired vs Wanted ────────────────────────────────────────────────

.build_chart9 <- function(df, total_respondents) {
  admired_exp <- .explode_col(df[nchar(df$langs_admired) > 0, ], "langs_admired")
  wanted_exp  <- .explode_col(df[nchar(df$langs_wanted)  > 0, ], "langs_wanted")

  admired_exp <- admired_exp[nchar(admired_exp$value) > 0, ]
  wanted_exp  <- wanted_exp[ nchar(wanted_exp$value)  > 0, ]

  admired_cnt <- .counts_vec(admired_exp$value)
  wanted_cnt  <- .counts_vec(wanted_exp$value)

  all_techs <- union(names(admired_cnt), names(wanted_cnt))

  loved_data <- list()
  for (tech in all_techs) {
    a <- if (!is.na(admired_cnt[tech])) as.integer(admired_cnt[tech]) else 0L
    w <- if (!is.na(wanted_cnt[tech]))  as.integer(wanted_cnt[tech])  else 0L
    if (a + w < 100) next
    loved_data <- c(loved_data, list(list(
      technology  = tech,
      admired     = a,
      wanted      = w,
      admired_pct = round(a / total_respondents * 100, 1),
      wanted_pct  = round(w / total_respondents * 100, 1),
      momentum    = as.integer(w - a)
    )))
  }

  loved_data <- loved_data[order(
    vapply(loved_data, `[[`, integer(1), "admired"), decreasing = TRUE
  )]
  if (length(loved_data) > 30) loved_data <- loved_data[seq_len(30)]

  list(data = loved_data, total = as.integer(total_respondents))
}


# ── Chart 10: Developer clustering ────────────────────────────────────────────

.build_chart10 <- function(df) {
  cluster_df <- df[df$role %in% .CLUSTER_ROLES &
                   nchar(df$experience_level) > 0, ]

  groups <- split(cluster_df, list(cluster_df$role, cluster_df$experience_level))

  out <- list()
  for (key in names(groups)) {
    grp <- groups[[key]]
    n   <- nrow(grp)
    if (n < 20) next

    role <- grp$role[1]
    exp  <- grp$experience_level[1]

    sal_sub <- grp$salary_yearly[
      !is.na(grp$salary_yearly) & grp$salary_yearly > 0 & grp$salary_yearly < 600000
    ]
    yrs_vals <- grp$years_coding[!is.na(grp$years_coding)]
    sat_vals <- grp$job_satisfaction[!is.na(grp$job_satisfaction)]
    ai_daily <- sum(grp$ai_usage == "Daily", na.rm = TRUE)

    out <- c(out, list(list(
      role          = role,
      experience    = exp,
      count         = as.integer(n),
      median_salary = if (length(sal_sub)) round(median(sal_sub)) else 0L,
      mean_years    = if (length(yrs_vals)) round(mean(yrs_vals), 1) else 0,
      mean_sat      = if (length(sat_vals)) round(mean(sat_vals), 2) else 0,
      ai_daily_pct  = round(ai_daily / n * 100, 1)
    )))
  }

  out <- out[order(
    vapply(out, `[[`, numeric(1), "median_salary"), decreasing = TRUE
  )]

  list(
    data      = out,
    roles     = as.list(.CLUSTER_ROLES),
    exp_order = as.list(.EXP_ORDER)
  )
}
