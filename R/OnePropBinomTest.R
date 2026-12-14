OnePropBinomTest <- function(x, n, p0,
                             alternative = c("two.sided", "less", "greater"),
                             s_level = 0.05) {
  
  alternative <- match.arg(alternative)

  # Input validation
  if (length(x) != 1 || is.na(x) || !is.finite(x) ||
      x < 0 || x != floor(x)) {
    stop("'x' must be a non-negative integer.")
  }
  
  if (length(n) != 1 || is.na(n) || !is.finite(n) ||
      n < 1 || n != floor(n)) {
    stop("'n' must be a positive integer.")
  }
  
  if (x > n) {
    stop("'x' cannot exceed 'n'.")
  }
  
  if (length(p0) != 1 || is.na(p0) || !is.finite(p0) ||
      p0 < 0 || p0 > 1) {
    stop("'p0' must be between 0 and 1.")
  }
  
  if (length(s_level) != 1 || is.na(s_level) ||
      !is.finite(s_level) || s_level <= 0 || s_level >= 1) {
    stop("'s_level' must be between 0 and 1.")
  }
  
  # Sample proportion
  phat <- x / n
  
  # Exact binomial test
  result <- binom.test(
    x = x,
    n = n,
    p = p0,
    alternative = alternative,
    conf.level = 1 - s_level
  )
  
  # Extract p-value
  p_value <- result$p.value
  
  dat <- c(
    x = x,
    n = n,
    phat = phat,
    p0 = p0,
    `P-Value` = p_value
  )
  
  # Format output
  dat <- sapply(dat, function(v) {
    if (is.null(v) || is.na(v) || is.nan(v)) {
      return(NA)
    } else if (v < 0.0001 && v > 0) {
      return(signif(v, 1))
    } else {
      return(round(v, 4))
    }
  })
  
  return(dat)
}

# Example usage:
# 
# OnePropBinomTest(9, 12, 0.5, alternative = "two.sided", s_level = 0.05)
# 
# OnePropBinomTest(6, 30, 0.05, alternative = "greater", s_level = 0.05)
# 
# OnePropBinomTest(14, 15, 0.7, alternative = "greater", s_level = 0.05)
# 
# OnePropBinomTest(0, 25, 0.1, alternative = "less", s_level = 0.05)
# 
# OnePropBinomTest(3, 20, 0.4, alternative = "less", s_level = 0.05)
# 
# OnePropBinomTest(7, 18, 0.25, alternative = "two.sided", s_level = 0.05)
# 
# OnePropBinomTest(48, 50, 0.8, alternative = "two.sided", s_level = 0.05)
#
# Edge Cases
#
# OnePropBinomTest(10, 20, 0.5, alternative = "two.sided", s_level = 0.05)
#
# OnePropBinomTest(20, 20, 0.5, alternative = "two.sided", s_level = 0.05)
#
# OnePropBinomTest(0, 10, 0, alternative = "two.sided", s_level = 0.05)