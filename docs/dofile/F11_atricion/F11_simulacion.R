# Sesion 11. Atricion. Lee F11_simulacion.csv (lo exporta F11_simulacion.do) y reproduce los bloques 1-3 y 5-9.
# Heckman por maxima verosimilitud (bloque 9) solo esta en el do-file.
# y esta vacio (NA) para quienes no se encontraron (r = 0).
d <- read.csv("F11_simulacion.csv")
q1 <- mean(d$r[d$z == 1]); q0 <- mean(d$r[d$z == 0])
cat(sprintf("1. Encontrados: con oferta %.3f, sin oferta %.3f\n", q1, q0))
enc <- d[d$r == 1, ]
cat(sprintf("2. Balance de x: todos %.4f; encontrados %.4f\n", coef(lm(x ~ z, d))["z"], coef(lm(x ~ z, enc))["z"]))
m1 <- mean(enc$y[enc$z == 1]); m0 <- mean(enc$y[enc$z == 0])
cat(sprintf("3. Comparacion entre encontrados: %.2f\n", m1 - m0))
ymin <- 0; ymax <- 1500  # soporte declarado: los extremos observados no acotan lo que falta
cat(sprintf("5. Manski: [%.1f, %.1f]\n", (q1*m1+(1-q1)*ymin)-(q0*m0+(1-q0)*ymax), (q1*m1+(1-q1)*ymax)-(q0*m0+(1-q0)*ymin)))
p <- (q1 - q0) / q1
yt <- enc$y[enc$z == 1]
# Percentiles como _pctile de Stata (definicion 2 de Hyndman y Fan)
lo <- quantile(yt, p, type = 2); hi <- quantile(yt, 1 - p, type = 2)
cat(sprintf("6. Lee: recorte %.4f; [%.1f, %.1f]\n", p, mean(yt[yt <= hi]) - m0, mean(yt[yt >= lo]) - m0))
ph <- predict(glm(r ~ z * x, family = binomial, data = d), type = "response")
enc$ipw <- 1 / ph[d$r == 1]
cat(sprintf("7. Reponderar por x: %.2f\n", coef(lm(y ~ z, enc, weights = ipw))["z"]))
for (k in list(list(8, "r", "y", "r ~ z + x + w"), list(9, "rb", "yb", "rb ~ z + x"))) {
  xb <- predict(glm(as.formula(k[[4]]), family = binomial(link = "probit"), data = d))
  d$imr <- dnorm(xb) / pnorm(xb)
  b <- coef(lm(as.formula(paste(k[[3]], "~ z + x + imr")), d[d[[k[[2]]]] == 1, ]))["z"]
  cat(sprintf("%d. Heckman (dos etapas), seleccion %s: %.2f\n", k[[1]], k[[4]], b))
}
