# Sesion 23. Inferencia en controles sinteticos: placebos. Lee F22_sinteticos.csv y reproduce los bloques 1, 3 y 4.
# Como synth: cada anio previo se divide por su desviacion estandar entre las unidades de esa corrida y los pesos se redondean a tres decimales.
library(quadprog)
d <- read.csv("F22_sinteticos.csv")
Y <- xtabs(ocup ~ anio + id, d); Y <- matrix(Y, nrow(Y), dimnames = dimnames(Y))
anios <- as.numeric(rownames(Y))

sintetico <- function(tratado, donantes, ultimo_pre, Y) {
  pre <- as.numeric(rownames(Y)) <= ultimo_pre
  sdv <- apply(Y[pre, c(tratado, donantes)], 1, sd)
  Z0 <- Y[pre, donantes] / sdv; z1 <- Y[pre, tratado] / sdv; J <- length(donantes)
  s <- solve.QP(crossprod(Z0) + diag(1e-10, J), crossprod(Z0, z1), cbind(rep(1, J), diag(J)), c(1, rep(0, J)), meq = 1)
  w <- setNames(round(pmax(s$solution, 0), 3), donantes)
  list(w = w, brecha = Y[, tratado] - drop(Y[, donantes] %*% w))
}

# Bloque 1. Placebos en el espacio
ids <- colnames(Y)
t <- do.call(rbind, lapply(ids, function(j) {
  don <- setdiff(ids, c(j, "1"))
  b <- sintetico(j, don, 2018, Y)$brecha; pre <- anios <= 2018
  data.frame(id = as.numeric(j), rmspe_pre = sqrt(mean(b[pre]^2)), rmspe_post = sqrt(mean(b[!pre]^2)), brecha_post = mean(b[!pre]))
}))
t$razon <- t$rmspe_post / t$rmspe_pre
t <- t[order(-t$razon), ]; t$puesto <- seq_len(nrow(t))
print(round(t, 2), row.names = FALSE)
p <- t$puesto[t$id == 1]
cat("Montana: puesto", p, "de", nrow(t), " valor p =", round(p / nrow(t), 3), "\n")
# Bloque 3. Placebo en el tiempo: fecha falsa 2014, solo datos hasta 2018
Yc <- Y[anios <= 2018, ]
r <- sintetico("1", setdiff(ids, "1"), 2013, Yc)
print(r$w[r$w > 0]); cat("brecha promedio 2014-2018 con fecha falsa:", round(mean(r$brecha[as.numeric(names(r$brecha)) >= 2014]), 2), "\n")
# Bloque 4. Dejar uno fuera: sin el departamento 15
r <- sintetico("1", setdiff(ids, c("1", "15")), 2018, Y)
print(r$w[r$w > 0])
cat("sin el 15: RMSPE previo", round(sqrt(mean(r$brecha[anios <= 2018]^2)), 3), " brecha promedio 2019-2024", round(mean(r$brecha[anios >= 2019]), 2), "\n")
