# Laboratorio de diferencias en diferencias (sesion 18): Ruta Empleo llega en dos olas. Caso ficticio.
# Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
# Paquetes: sandwich y lmtest (instalar_paquetes.R).
library(sandwich); library(lmtest)
v <- "ejemplo"
# Efectos fijos de municipio y de anio (quitando la media de cada municipio); errores agrupados, como xtreg, fe
twfe <- function(d, X) {
  Z <- data.frame(y = d$empleo, X, model.matrix(~ factor(anio), d)[, -1])
  Z <- as.data.frame(lapply(Z, function(x) x - ave(x, d$muni) + mean(x)))
  r <- lm(y ~ ., Z)
  G <- length(unique(d$muni)); N <- nrow(d); K <- length(coef(r))
  V <- vcovCL(r, cluster = d$muni, type = "HC0", cadjust = FALSE) * G / (G - 1) * (N - 1) / (N - K)
  coeftest(r, vcov = V, df = G - 1)
}

# Paso 1. Abrir la base (entrada = 0: el municipio nunca recibe el programa)
d <- read.csv(paste0("ruta_empleo_did_", v, ".csv"))
cat(length(unique(d$muni)), "municipios,", min(d$anio), "a", max(d$anio), "\n")
with(subset(d, anio == 2014), print(table(entrada, urbano)))

# Paso 2. Promedios por ola y anio
print(round(tapply(d$empleo, list(d$anio, d$entrada), mean), 1))
# Entre los que nunca entran: rurales (0) y urbanos (1)
n <- subset(d, entrada == 0); print(round(tapply(n$empleo, list(n$anio, n$urbano), mean), 1))

# Paso 3. Un solo numero: efectos fijos de municipio y de anio
d$d <- as.numeric(d$entrada > 0 & d$anio >= d$entrada)
print(twfe(d, data.frame(d = d$d))["d", ])

# Paso 4. Estudio de eventos: k = anios desde la entrada; referencia k = -1 (los que nunca entran van ahi)
d$k <- ifelse(d$entrada > 0, d$anio - d$entrada, -1)
ks <- setdiff(-5:5, -1)
E <- sapply(ks, function(k) as.numeric(d$k == k)); colnames(E) <- paste0("k", sub("-", "m", ks))
r <- twfe(d, E)
print(round(cbind(r[colnames(E), 1:2], confint(r)[colnames(E), ]), 2))

# Paso 5. Las comparaciones escondidas en el paso 3 (los pesos solo los da Stata)
m <- function(g, a) mean(d$empleo[d$entrada == g & d$anio >= a[1] & d$anio <= a[2]])
dd <- function(g, c, pre, post) (m(g, post) - m(g, pre)) - (m(c, post) - m(c, pre))
cat("2016 frente a nunca:", round(dd(2016, 0, c(2014, 2015), c(2016, 2021)), 2), "\n")
cat("2019 frente a nunca:", round(dd(2019, 0, c(2014, 2018), c(2019, 2021)), 2), "\n")
cat("2016 frente a 2019 (antes de 2019):", round(dd(2016, 2019, c(2014, 2015), c(2016, 2018)), 2), "\n")
cat("2019 frente a 2016 (los de 2016 como control):", round(dd(2019, 2016, c(2016, 2018), c(2019, 2021)), 2), "\n")

# Paso 6. Callaway-Sant'Anna: cada ola contra los que nunca entran, con el anio antes de entrar como base
w <- reshape(d[, c("muni", "anio", "empleo")], idvar = "muni", timevar = "anio", direction = "wide")
u <- d[d$anio == 2014, c("muni", "entrada", "urbano")]
w <- merge(u, w, by = "muni")
att <- function(g, t, con_urbano) {
  cambio <- w[[paste0("empleo.", t)]] - w[[paste0("empleo.", g - 1)]]
  trat <- w$entrada == g; nunca <- w$entrada == 0
  if (!con_urbano) return(mean(cambio[trat]) - mean(cambio[nunca]))
  # con urbano: a cada tratado se le resta el cambio promedio de los que nunca entran de su mismo tipo
  contra <- tapply(cambio[nunca], w$urbano[nunca], mean)
  mean(cambio[trat] - contra[as.character(w$urbano[trat])])
}
for (con in c(FALSE, TRUE)) {
  celdas <- do.call(rbind, lapply(c(2016, 2019), function(g)
    data.frame(g = g, k = 0:(2021 - g), att = sapply(g:2021, function(t) att(g, t, con)))))
  # las dos olas tienen 40 municipios: el promedio simple de las celdas es el de Stata
  cat(ifelse(con, "Con", "Sin"), "urbano:", round(mean(celdas$att), 2), "\n")
  if (con) print(round(tapply(celdas$att, celdas$k, mean), 2))
}

# Paso 7. La trampa: arreglar la tendencia urbana dentro del paso 3
UA <- model.matrix(~ factor(anio), d)[, -1] * d$urbano; colnames(UA) <- paste0("ua", 2015:2021)
print(twfe(d, data.frame(d = d$d, UA))["d", ])
