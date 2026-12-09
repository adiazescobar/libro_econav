# Sesion 20. Propensity score. Lee F20_pscore.csv (lo exporta F20_pscore.do) y reproduce los bloques 1-7.
# Los errores estandar de teffects (emparejamiento e IPW) solo los da Stata.
d <- read.csv("F20_pscore.csv")
X <- c("educ", "edad", "meses", "mujer")
# Bloque 1: ingenua, balance y celdas exactas
cat("Ingenua:", round(coef(lm(empleo ~ d, d))["d"], 4), "\n")
print(round(aggregate(d[X], list(d = d$d), mean), 2))
celda <- interaction(d[X], drop = TRUE)
nc <- ave(1 - d$d, celda, FUN = sum)
cat("inscritos sin pareja exacta:", sum(d$d == 1 & nc == 0), "de", sum(d$d), "\n")
# Bloque 2: propensity score (logit)
d$ps <- predict(glm(d ~ educ + edad + meses + mujer, binomial, d), type = "response")
print(round(sapply(split(d$ps, d$d), function(v) c(media = mean(v), min = min(v), max = max(v))), 4))
# Bloque 3: quintiles del propensity score (como xtile)
d$q <- findInterval(d$ps, quantile(d$ps, c(.2, .4, .6, .8), type = 2), left.open = TRUE) + 1
m <- tapply(d$empleo, list(d$q, d$d), mean); n <- table(d$q, d$d)
dif <- m[, "1"] - m[, "0"]
print(round(cbind(n0 = n[, "0"], n1 = n[, "1"], dif), 4))
cat("ATT por quintiles:", round(sum(dif * n[, "1"]) / sum(n[, "1"]), 4), "\n")
# Bloque 4: vecino mas cercano en el propensity score, con reemplazo; empates incluidos (como teffects psmatch)
c0 <- d[d$d == 0, ]; tr <- d[d$d == 1, ]
pareja <- function(p) { dist <- abs(c0$ps - p); mean(c0$empleo[dist <= min(dist) * (1 + 1e-12) + 1e-15]) }
cat("Emparejamiento por propensity score:", round(mean(tr$empleo - sapply(tr$ps, pareja)), 4), "\n")
# Bloque 5: IPW para el ATT: inscritos peso 1, no inscritos ps/(1-ps)
d$w <- ifelse(d$d == 1, 1, d$ps / (1 - d$ps))
cat("IPW:", round(coef(lm(empleo ~ d, d, weights = w))["d"], 4), "\n")
# Bloque 6: diferencias estandarizadas antes y despues de ponderar (como tebalance)
a <- d[d$d == 1, ]; b <- d[d$d == 0, ]
for (x in X) {
  mb <- weighted.mean(b[[x]], b$w)
  vb <- sum(b$w * (b[[x]] - mb)^2) / sum(b$w) * sum(b$w)^2 / (sum(b$w)^2 - sum(b$w^2))
  cat(x, round((mean(a[[x]]) - mean(b[[x]])) / sqrt((var(a[[x]]) + var(b[[x]])) / 2), 4),
      round((mean(a[[x]]) - mb) / sqrt((var(a[[x]]) + vb) / 2), 4), "\n")
}
# Bloque 7: pesos extremos y tamano efectivo
w <- d$w[d$d == 0]
cat("peso maximo:", round(max(w), 2), " tamano efectivo:", round(sum(w)^2 / sum(w^2), 1), "de", length(w), "\n")
