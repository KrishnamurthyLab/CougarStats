OnePropZTest <- function(x, n, p0,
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

  se <- sqrt((p0 * (1 - p0)) / n)

  zstat <- (phat - p0) / se

  # Calculate p-value
  if (alternative == "two.sided") {
    p_value <- 2 * pnorm(abs(zstat), lower.tail = FALSE)
    z.crit <- qnorm((1 - s_level) + s_level / 2)
  } else if (alternative == "less") {
    p_value <- pnorm(zstat, lower.tail = TRUE)
    z.crit <- -qnorm(1 - s_level)
  } else if (alternative == "greater") {
    p_value <- pnorm(zstat, lower.tail = FALSE)
    z.crit <- qnorm(1 - s_level)
  }

  dat <- sapply(c(x, n, phat, z.crit, se, zstat, p_value), function(v) {
    if (is.null(v) || is.na(v) || is.nan(v)) {
      return(NA)
    } else if (v < 0.0001 && v > 0) {
      return(signif(v, 1))
    } else {
      return(round(v, 4))
    }
  })

  names(dat) <- c("x", "n", "phat", "Z Critical", "Std Error", "Test Statistic", "P-Value")

  return(dat)
}

# Example usage:
# 
# OnePropZTest(1087, 1430, 0.73, alternative = "two.sided",  s_level = 0.05)
# 
# OnePropZTest(348, 1268, 0.30, alternative = "less",  s_level = 0.01)
# 
# OnePropZTest(615, 1430, 0.42, alternative = "greater",  s_level = 0.10)