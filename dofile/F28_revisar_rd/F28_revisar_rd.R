# Sesion 28. Como revisar una regresion discontinua. Lee F28_rd.csv (exportado por F28_revisar_rd.do) y reproduce los bloques 1-5.
# Requiere install.packages(c("rdrobust", "rddensity")).
library(rdrobust); library(rddensity)
d <- read.csv("F28_rd.csv")
ver <- function(r) cat(sprintf("efecto %6.3f  IC robusto [%6.3f, %6.3f]  h %6.2f  n efectivo %d / %d\n",
  r$coef[1], r$ci[3, 1], r$ci[3, 2], r$bws[1, 1], r$N_h[1], r$N_h[2]))
dens <- function(x) { t <- rddensity(x, c = 60)$test; cat(sprintf("densidad: T %6.3f  p %6.4f\n", t$t_jk, t$p_jk)) }

# Bloque 1. rdrobust en el mundo limpio: ventana escogida con un criterio y su intervalo
ver(rdrobust(d$matricula, d$puntaje, c = 60))
ver(rdrobust(d$matricula, d$puntaje, c = 60, h = 10, kernel = "uniform"))
# Bloque 2. Cuantos estudiantes hay a cada lado: la densidad
dens(d$puntaje)
dens(d$puntaje_m)
# Bloque 3. Caracteristicas previas en el umbral: no deberian saltar
for (v in c("privado", "educ_madre")) {
  ver(rdrobust(d[[v]], d$puntaje, c = 60))
  ver(rdrobust(d[[v]], d$puntaje_m, c = 60))
}
# Bloque 4. El efecto en el mundo manipulado
ver(rdrobust(d$matricula_m, d$puntaje_m, c = 60))
# Bloque 5. Umbrales falsos en el mundo limpio
a <- subset(d, puntaje < 60); b <- subset(d, puntaje >= 60)
ver(rdrobust(a$matricula, a$puntaje, c = 50))
ver(rdrobust(b$matricula, b$puntaje, c = 70))
