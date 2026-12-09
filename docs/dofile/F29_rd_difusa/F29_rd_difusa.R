# Sesion 29. Regresion discontinua difusa. Lee F29_rd.csv (exportado por F29_rd_difusa.do) y reproduce los bloques 1-5.
# Requiere install.packages(c("rdrobust", "AER")).
library(rdrobust); library(AER)
d <- read.csv("F29_rd.csv")
d$x <- d$puntaje - 60; d$elegible <- as.numeric(d$x >= 0)
ver <- function(r) cat(sprintf("efecto %6.3f  IC robusto [%6.3f, %6.3f]  h %6.2f  n efectivo %d / %d\n",
  r$coef[1], r$ci[3, 1], r$ci[3, 2], r$bws[1, 1], r$N_h[1], r$N_h[2]))

# Bloque 1. La regla ya no se cumple siempre
prop.table(table(d$elegible, d$beca), 1)
# Bloque 2. Primera etapa
ver(rdrobust(d$beca, d$puntaje, c = 60, h = 10, kernel = "uniform"))
# Bloque 3. Forma reducida
ver(rdrobust(d$matricula, d$puntaje, c = 60, h = 10, kernel = "uniform"))
# Bloque 4. Regresion discontinua difusa
ver(rdrobust(d$matricula, d$puntaje, c = 60, h = 10, kernel = "uniform", fuzzy = d$beca))
ver(rdrobust(d$matricula, d$puntaje, c = 60, fuzzy = d$beca))
# Bloque 5. Lo mismo con MC2E, y la comparacion equivocada (EE robustos HC0 como ivregress, HC1 como reg)
s <- subset(d, abs(x) <= 10)
vi <- ivreg(matricula ~ beca + x + elegible:x | elegible + x + elegible:x, data = s)
coeftest(vi, vcov = vcovHC(vi, type = "HC0"))["beca", ]
m <- lm(matricula ~ beca + x, s); coeftest(m, vcov = vcovHC(m, type = "HC1"))["beca", ]
