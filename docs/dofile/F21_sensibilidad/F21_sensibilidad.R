# Sesion 21. Diagnostico y sensibilidad. Lee F21_sensibilidad.csv (lo exporta F21_sensibilidad.do) y reproduce los bloques 1-6.
# Los errores estandar de teffects solo los da Stata.
d <- read.csv("F21_sensibilidad.csv")
X <- "educ + edad + meses + mujer"
ipw <- function(y, t, x = X) {
  ps <- fitted(glm(as.formula(paste(t, "~", x)), binomial, data = d))
  w <- ifelse(d[[t]] == 1, 1, ps / (1 - ps))
  list(b = unname(coef(lm(as.formula(paste(y, "~", t)), d, weights = w))[2]), ps = ps, w = w)
}
# Bloque 1. IPW en los dos escenarios
for (e in c("A", "B")) cat("IPW", e, ":", round(ipw(paste0("empleo", e), paste0("d", e))$b, 4), "\n")
# Bloque 2. Placebo con el empleo del anio anterior
for (e in c("A", "B")) cat("Placebo", e, ":", round(ipw("previo", paste0("d", e))$b, 4), "\n")
# Bloque 3. Empleo previo en el score
cat("B con previo en el score:", round(ipw("empleoB", "dB", paste(X, "+ previo"))$b, 4), "\n")
# Bloque 4. IPWRA: regresion del resultado en los no inscritos, ponderada, predicha para los inscritos
r <- ipw("empleoB", "dB"); c0 <- d$dB == 0
m0 <- lm(as.formula(paste("empleoB ~", X)), d[c0, ], weights = r$w[c0])
t1 <- d[d$dB == 1, ]
cat("IPWRA B:", round(mean(t1$empleoB - predict(m0, t1)), 4), "\n")
# Bloque 5. De donde sale el sesgo en B
m1 <- mean(t1$motivado); m0b <- weighted.mean(d$motivado[c0], r$w[c0])
cat("motivados: inscritos", round(m1, 3), " no inscritos ponderados", round(m0b, 3),
    " brecha", round(m1 - m0b, 3), " sesgo aprox", round(.20 * (m1 - m0b), 4), "\n")
# Bloque 6. Sensibilidad en A
ipwA <- ipw("empleoA", "dA")$b
for (g in c(.1, .2, .3, .5)) cat("brecha", g, ": la variable tendria que subir el empleo", round(100 * ipwA / g, 1), "puntos\n")
print(round(coef(lm(as.formula(paste("empleoA ~", X)), d[d$dA == 0, ]))[c("educ", "meses")], 4))
print(round(aggregate(cbind(educ, meses) ~ dA, d, mean), 2))
