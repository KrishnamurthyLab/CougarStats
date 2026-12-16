## Paired Sign Test: calculations and display helpers used by statInfr.R

## Test: exact binomial, differences equal to md are dropped.
## CI: built by BSDA from ALL paired differences (ties included).
signTestPaired <- function(x, y, md = 0, alternative = "two.sided",
                           conf_level = 0.95) {
  if (length(x) != length(y))
    stop("x and y must have the same length.")
  if (!is.numeric(x) || !is.numeric(y))
    stop("Both x and y must be numeric.")
  if (!is.numeric(md) || length(md) != 1 || !is.finite(md))
    stop("md must be a single finite number.")

  ## drop incomplete pairs, remembering the original pair numbers
  keep <- is.finite(x) & is.finite(y)
  if (!any(keep))
    stop("No valid paired observations remain.")

  ## rounding removes floating point noise, e.g. 9.7 - 9.5 != 0.2
  d  <- round(x[keep] - y[keep], 10)
  md <- round(md, 10)
  if (all(d == md))
    stop("Every difference equals md, so no pairs remain for the test.")

  ## one-sample call on d is the same procedure as the paired call
  res <- BSDA::SIGN.test(d, md = md, alternative = alternative,
                         conf.level = conf_level)
  list(
    pair    = which(keep),
    d       = d,
    md      = md,
    n_total = length(d),
    n_tied  = sum(d == md),
    n       = sum(d != md),
    s_plus  = sum(d > md),
    s_minus = sum(d < md),
    median  = median(d),
    p_value = res$p.value,
    ci      = as.numeric(res$conf.int),
    ## NULL when the sample is too small to reach conf_level
    ci_table = res$Confidence.Intervals,
    conf_level = attr(res$conf.int, "conf.level")
  )
}

## hyp is TwoPopHypTestInfo(); only used for hypothesis testing
signTestResultsUI <- function(res, type, hyp = NULL, alpha = NULL) {
  num <- function(v) {
    ifelse(is.finite(v), format(round(v, 4), trim = TRUE),
           ifelse(v > 0, "\\infty", "-\\infty"))
  }

  counts <- p(sprintf(
    "Pairs: %d. Positive signs: %d. Negative signs: %d. Differences equal to %s: %d.",
    res$n_total, res$s_plus, res$s_minus, num(res$md), res$n_tied))

  if (type == "Confidence Interval") {
    rows <- if (!is.null(res$ci_table)) {
      tags$table(
        class = "table table-bordered", style = "width: auto;",
        tags$tr(tags$th("Interval"), tags$th("Confidence level"),
                tags$th("Lower"), tags$th("Upper")),
        lapply(seq_len(nrow(res$ci_table)), function(i) {
          tags$tr(tags$td(rownames(res$ci_table)[i]),
                  tags$td(sprintf("%.2f%%", 100 * res$ci_table[i, 1])),
                  tags$td(num(res$ci_table[i, 2])),
                  tags$td(num(res$ci_table[i, 3])))
        }))
    } else {
      p(sprintf("The sample is too small for the requested level; the range of the differences has %.2f%% confidence.",
                100 * res$conf_level))
    }

    return(withMathJax(tagList(
      counts,
      p(sprintf("Sample median of the differences: %s", num(res$median))),
      p(sprintf("\\( %s \\le \\tilde{\\mu}_d \\le %s \\) (%.2f%% confidence)",
                num(res$ci[1]), num(res$ci[2]), 100 * res$conf_level)),
      rows,
      p("All paired differences, including those equal to the hypothesized median difference, are used for the confidence interval.")
    )))
  }

  reject <- res$p_value <= alpha
  withMathJax(tagList(
    p(sprintf("\\( H_0: \\tilde{\\mu}_d %s %s \\)", hyp$nullHyp, num(res$md))),
    p(sprintf("\\( H_a: \\tilde{\\mu}_d %s %s \\)", hyp$altHyp, num(res$md))),
    p(sprintf("\\( \\alpha = %s \\)", alpha)),
    counts,
    p(sprintf("Test statistic: \\( S^{+} = %d \\), where \\( S^{+} \\sim \\text{Bin}(%d, 0.5) \\) under \\( H_0 \\)",
              res$s_plus, res$n)),
    p(sprintf("Exact p-value: %s", format(round(res$p_value, 4), nsmall = 4))),
    p(tags$b(if (reject) "Decision: reject H0." else "Decision: do not reject H0.")),
    p(sprintf("At the %s%% significance level, there is %s evidence for the alternative hypothesis about the median difference.",
              100 * alpha, if (reject) "sufficient" else "insufficient"))
  ))
}

signTestTable <- function(res) {
  data.frame(
    Pair       = res$pair,
    Difference = res$d,
    Sign       = c("Negative", "Tie", "Positive")[sign(res$d - res$md) + 2]
  )
}
