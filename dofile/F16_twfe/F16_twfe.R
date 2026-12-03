# Sesion 16. DiD con muchos anios. Lee F16_twfe.csv (lo exporta F16_twfe.do) y reproduce los bloques 1-6.
library(sandwich); library(lmtest)
d <- read.csv("F16_twfe.csv")
# Efectos fijos de municipio y anio (quitando la media de cada municipio); errores agrupados, como xtreg, fe
twfe <- function(y, X) {
  Z <- data.frame(y = d[[y]], X, model.matrix(~ factor(anio), d)[, -1])
  Z <- as.data.frame(lapply(Z, function(v) v - ave(v, d$muni) + mean(v)))
  r <- lm(y ~ ., Z)
  G <- length(unique(d$muni)); N <- nrow(d); K <- length(coef(r))
  V <- vcovCL(r, cluster = d$muni, type = "HC0", cadjust = FALSE) * G / (G - 1) * (N - 1) / (N - K)
  coeftest(r, vcov = V, df = G - 1)
}
# Bloque 1: medias por grupo y anio
print(round(tapply(d$yD, list(d$anio, d$cohorte), mean), 2))
# Bloque 2: efecto constante
print(twfe("yC", data.frame(d = d$d))["d", ])
# Bloque 3: estudio de eventos, referencia k = -1 (los que nunca entran tambien)
ks <- setdiff(-5:5, -1)
E <- sapply(ks, function(k) as.numeric(!is.na(d$k) & d$k == k)); colnames(E) <- paste0("k", sub("-", "m", ks))
r <- twfe("yD", E); print(round(r[colnames(E), 1:2], 2))
# Bloque 4: un solo numero
print(twfe("yD", data.frame(d = d$d))["d", ])
# Bloque 5: las cuatro comparaciones 2x2 (los pesos solo los da Stata)
m <- function(g, a) mean(d$yD[d$cohorte == g & d$anio >= a[1] & d$anio <= a[2]])
dd <- function(g, c, pre, post) (m(g, post) - m(g, pre)) - (m(c, post) - m(c, pre))
cat(sprintf("2016 frente a nunca %.2f; 2019 frente a nunca %.2f; 2016 frente a 2019 %.2f; 2019 frente a 2016 %.2f\n",
            dd(2016, 0, c(2014, 2015), c(2016, 2021)), dd(2019, 0, c(2014, 2018), c(2019, 2021)),
            dd(2016, 2019, c(2014, 2015), c(2016, 2018)), dd(2019, 2016, c(2016, 2018), c(2019, 2021))))
# Bloque 6: cada grupo contra los que nunca entran, base = anio antes de entrar (Callaway y Sant'Anna)
att <- do.call(rbind, lapply(c(2016, 2019), function(g) data.frame(g = g, k = 0:(2021 - g),
         att = sapply(g:2021, function(t) dd(g, 0, c(g - 1, g - 1), c(t, t))))))
cat(sprintf("Un numero: %.2f\n", mean(att$att)))   # los dos grupos tienen 50 municipios
print(round(tapply(att$att, att$k, mean), 2))
