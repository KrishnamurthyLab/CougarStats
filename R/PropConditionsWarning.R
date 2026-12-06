PropConditionsWarning <- function(n, p, symbol = "\\hat{p}", min_count = 10,
                                  lcl = NULL, ucl = NULL)
{
  successes <- n * p
  failures  <- n * (1 - p)
  fmt       <- function(v) format(round(v, 2), trim = TRUE, scientific = FALSE)
  
  msgs <- character(0)
  
  # Success/failure condition
  if (!anyNA(c(successes, failures)) && (successes < min_count || failures < min_count)) {
    msgs <- c(msgs, sprintf(
      "The normal approximation works best when \\( n%s \\ge %g \\) and \\( n(1 - %s) \\ge %g \\); here \\( n%s = %s \\) and \\( n(1 - %s) = %s \\).",
      symbol, min_count, symbol, min_count, symbol, fmt(successes), symbol, fmt(failures)))
  }
  
  # Interval outside the possible range (CI only: pass lcl/ucl)
  if (!is.null(lcl) && !is.null(ucl) && !anyNA(c(lcl, ucl)) && (lcl < 0 || ucl > 1)) {
    msgs <- c(msgs, "The interval extends beyond the possible range for a proportion (0 to 1).")
  }
  
  if (length(msgs) == 0) return(NULL)
  
  div(
    class = "alert alert-warning",
    style = "padding: 8px 12px; font-size: 16px;",
    icon("triangle-exclamation"),
    HTML(" <strong>Rule of Thumb for Normal Approximation:</strong> "),
    paste(msgs, collapse = " "),
    " Consider the Wilson score or Exact (Clopper\u2013Pearson) method."
  )
}