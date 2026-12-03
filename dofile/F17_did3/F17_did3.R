# Sesion 17. Cuando tendencias paralelas no es creible. Lee F17_did3.csv (lo exporta F17_did3.do) y reproduce los bloques 1-6.
library(sandwich); library(lmtest)
d <- read.csv("F17_did3.csv")
# Errores agrupados por municipio, CR1 con G - 1 grados de libertad, como Stata
ols <- function(f, s) { r <- lm(f, s); coeftest(r, vcov = vcovCL(r, cluster = s$muni, type = "HC1"), df = length(unique(s$muni)) - 1) }
ver <- function(ct, c, nombre) cat(sprintf("%s: %.2f (EE %.2f)\n", nombre, ct[c, 1], ct[c, 2]))
s2 <- subset(d, anio %in% c(2017, 2019)); j2 <- subset(s2, joven == 1)
# Bloque 1
print(with(subset(d, anio == 2014 & joven == 1), table(urbano, d)))
ct <- ols(yA ~ d * post, j2); ver(ct, "d:post", "DiD jovenes 2017-2019"); did <- ct["d:post", 1]
# Bloque 2: estudio de eventos con efectos fijos de municipio y anio, como xtreg, fe
j <- subset(d, joven == 1); ks <- c(-4, -3, -2, 0, 1, 2)
E <- sapply(ks, function(k) as.numeric(j$d == 1 & j$k == k)); colnames(E) <- paste0("k", sub("-", "m", ks))
A <- model.matrix(~ factor(anio), j)[, -1]
eventos <- function(extra = NULL) {
  Z <- if (is.null(extra)) data.frame(y = j$yA, E, A) else data.frame(y = j$yA, E, A, extra)
  Z <- as.data.frame(lapply(Z, function(v) v - ave(v, j$muni) + mean(v)))
  c(coef(lm(y ~ ., Z))[colnames(E)], km1 = 0)[c("km4", "km3", "km2", "km1", "k0", "k1", "k2")]
}
b <- eventos()
print(round(b, 2))
pend <- coef(lm(b[1:4] ~ c(-4, -3, -2, -1)))[2]
# Bloque 3: firmar y acotar el sesgo
cat(sprintf("Pendiente previa %.2f; sesgo en dos anios %.2f; DiD menos sesgo %.2f\n", pend, 2 * pend, did - 2 * pend))
cat(sprintf("Para que el efecto fuera cero: %.2f por anio, %.1f veces la de antes\n", did / 2, did / 2 / pend))
# Bloque 4: dentro de urbanos y rurales
print(round(with(j, tapply(yA, list(anio = anio, urbano = urbano, d = d), mean)), 2))
ver(ols(yA ~ d * post, subset(j2, urbano == 1)), "d:post", "Urbanos")
ver(ols(yA ~ d * post, subset(j2, urbano == 0)), "d:post", "Rurales")
ver(ols(yA ~ d * post + urbano * post, j2), "d:post", "Con anio distinto para urbanos")
U <- A * j$urbano; colnames(U) <- paste0("u", seq_len(ncol(U)))   # efecto de anio distinto para urbanos
cat("Estudio de eventos con anio distinto para urbanos:\n"); print(round(eventos(U), 2))
# Bloque 5: escenario B
ver(ols(yB ~ d * post, j2), "d:post", "Escenario B, jovenes")
ver(ols(yB ~ d * post, subset(s2, joven == 0)), "d:post", "Escenario B, adultos")
# Bloque 6: triple diferencias
ver(ols(yB ~ d * post * joven, s2), "d:post:joven", "Triple diferencias")
