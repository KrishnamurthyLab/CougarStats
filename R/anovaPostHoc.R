## Multiple-comparison procedures for one-way ANOVA.
## Each procedure has a pure *_compute() function (testable without Shiny)
## and a *_ui() function that renders it. Needs only shiny and base R.

## data: data frame with columns `values` (numeric) and `ind` (group)
tukey_compute <- function(data, alpha = 0.05) {
  data$ind <- droplevels(factor(data$ind))
  fit <- aov(values ~ ind, data = data)

  n     <- tapply(data$values, data$ind, length)
  means <- tapply(data$values, data$ind, mean)
  k     <- nlevels(data$ind)
  df    <- fit$df.residual
  mse   <- sum(residuals(fit)^2) / df
  qcrit <- qtukey(1 - alpha, nmeans = k, df = df)

  pairs <- combn(levels(data$ind), 2)
  g1 <- pairs[2, ]   # same direction as TukeyHSD(): later level minus earlier
  g2 <- pairs[1, ]

  diff <- as.numeric(means[g1] - means[g2])
  se   <- as.numeric(sqrt(mse / 2 * (1 / n[g1] + 1 / n[g2])))
  q    <- abs(diff) / se

  list(
    table = data.frame(
      comparison = paste(g1, "-", g2),
      diff = diff, se = se, q = q,
      lower = diff - qcrit * se,
      upper = diff + qcrit * se,
      p = ptukey(q, nmeans = k, df = df, lower.tail = FALSE)
    ),
    k = k, df = df, mse = mse, qcrit = qcrit, alpha = alpha,
    balanced = length(unique(as.vector(n))) == 1
  )
}

tukey_ui <- function(res) {
  f4 <- function(x) sprintf("%.4f", x)
  t  <- res$table
  p  <- ifelse(t$p < 0.0001, "< 0.0001", f4(t$p))

  center <- "text-align: center; vertical-align: middle;"
  header <- list("Comparison", "Mean difference", "SE",
                 HTML("q<sub>obs</sub>"),
                 "Lower limit", "Upper limit", "Adjusted p-value", "Reject H\u2080?")
  rows <- lapply(seq_len(nrow(t)), function(i) {
    cells <- c(t$comparison[i], f4(t$diff[i]), f4(t$se[i]), f4(t$q[i]),
               f4(t$lower[i]), f4(t$upper[i]), p[i],
               if (t$p[i] <= res$alpha) "Yes" else "No")
    tags$tr(lapply(cells, function(x) tags$td(style = center, x)))
  })

  alpha2 <- sprintf("%.2f", res$alpha)   # keeps the trailing zero: 0.10
  indent <- "margin-left: 2em;"
  space  <- "margin-bottom: 14px;"
  q_sym <- "q_{\\alpha;\\,k,\\,n-k}"

  withMathJax(tagList(
    p(tags$b(sprintf("Simultaneous %s%% Confidence Interval", 100 * (1 - res$alpha)))),
    p("For \\( (\\mu_i - \\mu_j) \\):"),
    p(style = indent, sprintf("\\( \\displaystyle CI = (\\bar{x}_i - \\bar{x}_j) \\pm \\left( %s \\cdot SE_{ij} \\right) \\)", q_sym)),
    p("where"),
    tags$ul(
      tags$li(style = space, "\\( SE_{ij} = \\sqrt{\\dfrac{MSW}{2}\\left(\\dfrac{1}{n_i}+\\dfrac{1}{n_j}\\right)} \\) is the standard error used with the studentized range, for groups \\( i \\) and \\( j \\)."),
      tags$li(style = space, sprintf("\\( %s = q_{%s;\\,%s,\\,%s} = %s \\) is the studentized range critical value.",
                      q_sym, alpha2, res$k, res$df, f4(res$qcrit))),
      tags$li(style = space, sprintf("\\( MSW = \\dfrac{SSW}{n-k} = %s \\) is the mean square within groups from the ANOVA table.",
                      f4(res$mse)))
    ),
    p(tags$b("Hypothesis Test")),
    p("For each pair of groups \\( i \\) and \\( j \\):"),
    p("\\( H_0: \\mu_i = \\mu_j \\)", tags$br(),
      "\\( H_a: \\mu_i \\neq \\mu_j \\)"),
    p(sprintf("\\( \\alpha = %s \\)", alpha2)),
    p(tags$b("Test Statistic:")),
    p(style = indent, "\\( \\displaystyle q_{obs} = \\dfrac{|\\bar{x}_i - \\bar{x}_j|}{SE_{ij}} \\)"),
    p(tags$b("Decision Rule:")),
    p(sprintf("Reject \\( H_0 \\) if \\( q_{obs} > %s = %s \\), or equivalently if the adjusted p-value is at most \\( \\alpha = %s \\).",
              q_sym, f4(res$qcrit), alpha2)),
    tags$div(style = "overflow-x: auto;",
      tags$table(class = "table table-bordered table-striped",
        style = "width: auto;",
        tags$thead(tags$tr(lapply(header, function(x) tags$th(style = center, x)))),
        tags$tbody(rows)))
  ))
}

## ---------------- Bonferroni ----------------
## Pairwise t tests with the pooled SD (MSW from the ANOVA).
bonferroni_compute <- function(data, alpha = 0.05) {
  data$ind <- droplevels(factor(data$ind))
  fit <- aov(values ~ ind, data = data)

  n     <- tapply(data$values, data$ind, length)
  means <- tapply(data$values, data$ind, mean)
  k     <- nlevels(data$ind)
  m     <- choose(k, 2)
  df    <- fit$df.residual
  msw   <- sum(residuals(fit)^2) / df
  tcrit <- qt(1 - alpha / (2 * m), df)

  pairs <- combn(levels(data$ind), 2)
  g1 <- pairs[2, ]   # later level minus earlier, as for Tukey
  g2 <- pairs[1, ]

  diff  <- as.numeric(means[g1] - means[g2])
  se    <- as.numeric(sqrt(msw * (1 / n[g1] + 1 / n[g2])))
  t_obs <- diff / se
  p_raw <- 2 * pt(abs(t_obs), df, lower.tail = FALSE)

  list(
    table = data.frame(
      comparison = paste(g1, "-", g2),
      diff = diff, se = se, t = t_obs,
      lower = diff - tcrit * se,
      upper = diff + tcrit * se,
      p_raw = p_raw,
      p = pmin(1, m * p_raw)
    ),
    k = k, m = m, df = df, msw = msw, tcrit = tcrit, alpha = alpha
  )
}

bonferroni_ui <- function(res) {
  f4 <- function(x) sprintf("%.4f", x)
  fp <- function(x) ifelse(x < 0.0001, "< 0.0001", f4(x))
  t  <- res$table

  center <- "text-align: center; vertical-align: middle;"
  header <- list("Comparison", "Mean difference", "SE",
                 HTML("t<sub>obs</sub>"), "Lower limit", "Upper limit",
                 "Unadjusted p-value", "Adjusted p-value", "Reject H\u2080?")
  rows <- lapply(seq_len(nrow(t)), function(i) {
    cells <- c(t$comparison[i], f4(t$diff[i]), f4(t$se[i]), f4(t$t[i]),
               f4(t$lower[i]), f4(t$upper[i]), fp(t$p_raw[i]), fp(t$p[i]),
               if (t$p[i] <= res$alpha) "Yes" else "No")
    tags$tr(lapply(cells, function(x) tags$td(style = center, x)))
  })

  alpha2 <- sprintf("%.2f", res$alpha)
  indent <- "margin-left: 2em;"
  space  <- "margin-bottom: 14px;"
  t_sym  <- "t_{\\alpha/(2m),\\,n-k}"

  withMathJax(tagList(
    p(tags$b(sprintf("Simultaneous Confidence Intervals (at least %s%%)",
                     100 * (1 - res$alpha)))),
    p("For \\( (\\mu_i - \\mu_j) \\):"),
    p(style = indent, sprintf("\\( \\displaystyle CI = (\\bar{x}_i - \\bar{x}_j) \\pm \\left( %s \\cdot SE_{ij} \\right) \\)", t_sym)),
    p(tags$b("Hypothesis Test")),
    p("For each pair of groups \\( i \\) and \\( j \\):"),
    p("\\( H_0: \\mu_i = \\mu_j \\)", tags$br(),
      "\\( H_a: \\mu_i \\neq \\mu_j \\)"),
    p(sprintf("\\( \\alpha = %s \\)", alpha2)),
    p(tags$b("Test Statistic:")),
    p(style = indent, "\\( \\displaystyle t_{obs} = \\dfrac{\\bar{x}_i - \\bar{x}_j}{SE_{ij}} \\)"),
    p("where"),
    tags$ul(
      tags$li(style = space, "\\( SE_{ij} = \\sqrt{MSW\\left(\\dfrac{1}{n_i}+\\dfrac{1}{n_j}\\right)} \\) is the standard error of the difference between two sample means."),
      tags$li(style = space, sprintf("\\( MSW = \\dfrac{SSW}{n-k} = %s \\) is the mean square within groups from the ANOVA table.",
                                     f4(res$msw))),
      tags$li(style = space, sprintf("\\( m = \\dfrac{k(k-1)}{2} = %s \\) is the number of distinct pairwise comparisons.",
                                     res$m)),
      tags$li(style = space, sprintf("\\( %s = t_{%.4f,\\,%s} = %s \\) is the critical value.",
                                     t_sym, res$alpha / (2 * res$m), res$df, f4(res$tcrit)))
    ),
    p(tags$b("Decision Rule:")),
    p(sprintf("Reject \\( H_0 \\) if \\( |t_{obs}| > %s = %s \\). Equivalently, reject if the adjusted p-value \\( = \\min(1,\\, m \\times \\text{unadjusted p-value}) \\) is at most \\( \\alpha = %s \\), or if the unadjusted p-value is at most \\( \\alpha/m = %s \\).",
              t_sym, f4(res$tcrit), alpha2, f4(res$alpha / res$m))),
    tags$div(style = "overflow-x: auto;",
      tags$table(class = "table table-bordered table-striped",
        style = "width: auto;",
        tags$thead(tags$tr(lapply(header, function(x) tags$th(style = center, x)))),
        tags$tbody(rows)))
  ))
}
