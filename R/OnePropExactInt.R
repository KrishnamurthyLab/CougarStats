OnePropExactInterval <- function(x, n, c_level = 0.95)
{
  a <- 1 - c_level
  
  c(x = x, n = n, phat = x / n,
    LCL = if (x == 0) 0 else qbeta(a / 2, x, n - x + 1),
    UCL = if (x == n) 1 else qbeta(1 - a / 2, x + 1, n - x))
}

# Note: These return full precision, unlike OnePropZInterval, which rounds to 4 decimals.
# Round only when printing in onePropCI.
# The exact helper has no "Z Critical" element, so the Exact branch of the output must not index it.

# Example usage (95%):
#
# OnePropExactInterval(20, 100, 0.95)    # LCL 0.1267, UCL 0.2918
# Matches: binom.test(20, 100)$conf.int

# OnePropExactInterval(0, 20, 0.95)      # LCL 0,      UCL 0.1684