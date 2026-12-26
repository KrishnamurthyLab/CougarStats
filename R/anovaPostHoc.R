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
  method <- if (res$balanced) "Tukey's HSD" else "Tukey-Kramer"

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
    p(tags$b(paste(method, "procedure"))),
    p(tags$b(sprintf("Simultaneous %s%% Confidence Interval", 100 * (1 - res$alpha)))),
    p("For \\( (\\mu_i - \\mu_j) \\):"),
    p(style = indent, sprintf("\\( \\displaystyle (\\bar{x}_i - \\bar{x}_j) \\pm %s \\, SE_{ij} \\)", q_sym)),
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
