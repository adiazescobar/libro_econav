# F10_simulacion.R
# Sesion 10: lee la muestra que exporta F10_simulacion.do (F10_simulacion.csv) y reproduce los bloques 1 a 4 y 7.
# El bloque 5 (ivregress) da el mismo coeficiente que el cociente de Wald; sus errores estandar se ven en la unidad de VI.
library(sandwich); library(lmtest)
d <- read.csv("F10_simulacion.csv")
rob <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))
rob(lm(y ~ d, data = d))                                                  # 1. as-treated
rob(lm(y ~ z, data = subset(d, (z == 1 & d == 1) | (z == 0 & d == 0))))   # 2. per-protocol
itt <- coef(lm(y ~ z, data = d))["z"]; rob(lm(y ~ z, data = d))           # 3. ITT
fe <- coef(lm(d ~ z, data = d))["z"]                                      # 4. primera etapa y Wald
cat(sprintf("Primera etapa = %.4f   ITT / primera etapa = %.4f\n", fe, itt / fe))
# 7. Lo que los datos dicen de cada tipo
pi_s <- mean(d$d[d$z == 0]); pi_n <- 1 - mean(d$d[d$z == 1]); pi_c <- 1 - pi_s - pi_n
cat(sprintf("Siempre: %.3f   Nunca: %.3f   Cumplidores: %.3f\n", pi_s, pi_n, pi_c))
cat(sprintf("Siempre, con programa: %.1f   Nunca, sin programa: %.1f\n", mean(d$y[d$z == 0 & d$d == 1]), mean(d$y[d$z == 1 & d$d == 0])))
yd <- d$y * d$d; yn <- d$y * (1 - d$d)
y1c <- (mean(yd[d$z == 1]) - mean(yd[d$z == 0])) / pi_c
y0c <- (mean(yn[d$z == 0]) - mean(yn[d$z == 1])) / pi_c
cat(sprintf("Cumplidores: con programa %.1f, sin programa %.1f, diferencia %.2f\n", y1c, y0c, y1c - y0c))
