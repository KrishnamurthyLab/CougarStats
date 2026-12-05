OnePropWilsonInterval <- function(x, n, c_level = 0.95)
{
  phat <- x / n
  z    <- qnorm(1 - (1 - c_level) / 2)
  d    <- 1 + z^2 / n
  ctr  <- (phat + z^2 / (2 * n)) / d
  me   <- (z / d) * sqrt(phat * (1 - phat) / n + z^2 / (4 * n^2))
  
  c(x = x, n = n, phat = phat, "Z Critical" = z, "Center" = ctr, ME = me,
    LCL = max(0, ctr - me), UCL = min(1, ctr + me))  # max/min only guard floating-point error
}

# Note: These return full precision, unlike OnePropZInterval, which rounds to 4 decimals.
# Round only when printing in onePropCI.

# Example usage (95%):
#
# OnePropWilsonInterval(20, 100, 0.95)   # LCL 0.1334, UCL 0.2888
# Matches: prop.test(20, 100, correct = FALSE)$conf.int

# OnePropWilsonInterval(0, 20, 0.95)     # LCL 0,      UCL 0.1611
