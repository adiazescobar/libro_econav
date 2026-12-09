# Sesion 27. Regresion discontinua nitida. Lee F27_rd.csv (exportado por F27_rd.do) y reproduce los bloques 1-5.
library(sandwich); library(lmtest)
d <- read.csv("F27_rd.csv")
rob <- function(m, v) coeftest(m, vcov = vcovHC(m, type = "HC1"))[v, 1:2]

# Bloque 1. La regla
table(d$beca, d$puntaje >= 60)
# Bloque 2. Comparar con y sin beca
rob(lm(matricula ~ beca, d), "beca")
# Bloque 3. Controlar por el puntaje en toda la muestra
rob(lm(matricula ~ beca + x, d), c("beca", "x"))
# Bloque 4. Regresion lineal local, ventana de 10 puntos
rob(lm(matricula ~ beca * x, subset(d, abs(x) <= 10)), c("beca", "x"))
# Bloque 5. El ancho de la ventana
for (h in c(20, 10, 5, 2.5)) {
  s <- subset(d, abs(x) <= h); r <- rob(lm(matricula ~ beca * x, s), "beca")
  cat(sprintf("ventana %4.1f:  efecto %6.3f  (EE %5.3f)  n = %d\n", h, r[1], r[2], nrow(s)))
}
