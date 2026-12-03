# Sesion 12. Poder estadistico (version R del do-file F12_poder.do).
# La simulacion usa otro generador: sus numeros se parecen a los de Stata, no son identicos.
set.seed(20270304)
z <- qnorm(.975)

# Formula de Stata (prueba de proporciones de Pearson, dos colas)
poder <- function(p0, p1, n) {        # n por grupo
  pb <- (p0 + p1) / 2; d <- abs(p1 - p0)
  s1 <- sqrt(p0 * (1 - p0) + p1 * (1 - p1)); s0 <- z * sqrt(2 * pb * (1 - pb))
  pnorm((d * sqrt(n) - s0) / s1) + pnorm((-d * sqrt(n) - s0) / s1)   # las dos colas
}
n_grupo <- function(p0, p1, pw = .8) {
  pb <- (p0 + p1) / 2; d <- abs(p1 - p0)
  ceiling(((z * sqrt(2 * pb * (1 - pb)) + qnorm(pw) * sqrt(p0 * (1 - p0) + p1 * (1 - p1))) / d)^2)
}

# Bloque 1. Repetir el experimento 2.000 veces
uno <- function(n = 1000, p0 = .55, p1 = .60) {
  y0 <- runif(n) < p0; y1 <- runif(n) < p1
  b <- mean(y1) - mean(y0)
  se <- sqrt(var(y1) / n + var(y0) / n)
  c(b = b, rechaza = abs(b / se) > z)
}
sim <- t(replicate(2000, uno()))
cat("Efecto promedio", mean(sim[, "b"]), " poder simulado", mean(sim[, "rechaza"]), "\n")
cat("Poder por formula", round(poder(.55, .60, 1000), 4), "\n")
cat("Efecto promedio entre los que rechazan", mean(sim[sim[, "rechaza"] == 1, "b"]), "\n")

# Bloque 2. N para 80% de poder
n2 <- n_grupo(.55, .60); cat("N =", 2 * n2, " por grupo", n2, "\n")

# Bloque 3. MDE con 2.000 personas
mde <- uniroot(function(p1) poder(.55, p1, 1000) - .8, c(.551, .9))$root - .55
cat("MDE =", round(mde, 4), "\n")

# Bloque 4. Implementacion
cat("Incumplimiento (efecto 2,5 puntos): N =", 2 * n_grupo(.55, .575), "\n")
cat("Atricion 20%: reclutar", ceiling(2 * n2 / .8), "\n")
deff <- 1 + (20 - 1) * .05
cat("Grupos de 20, rho 0,05: barrios por grupo", ceiling(n2 * deff / 20), "\n")
