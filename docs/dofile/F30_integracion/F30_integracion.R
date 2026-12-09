# Sesion 30. Un programa, varias preguntas. Lee F30_beca.csv (exportado por F30_integracion.do) y reproduce los bloques 1-4.
# Requiere install.packages(c("rdrobust", "AER")). El bloque 4 con pesos de cumplidores necesita la motivacion: solo en el do-file.
library(rdrobust); library(AER)
d <- read.csv("F30_beca.csv"); d$elegible <- as.numeric(d$puntaje >= 60)
rob <- function(m, v, t = "HC1") coeftest(m, vcov = vcovHC(m, type = t))[v, 1:2]

# Bloque 1. Becados frente a no becados, sin y con controles
rob(lm(matricula ~ beca, d), "beca")
rob(lm(matricula ~ beca + puntaje + estrato_alto, d), "beca")
# Bloque 2. En el umbral: efecto de ofrecer la beca (forma reducida) y de recibirla (difusa)
r0 <- rdrobust(d$matricula, d$puntaje, c = 60)
cat(sprintf("Ofrecer: %.3f  IC robusto [%.3f, %.3f]\n", r0$coef[1], r0$ci[3, 1], r0$ci[3, 2]))
r <- rdrobust(d$matricula, d$puntaje, c = 60, fuzzy = d$beca)
cat(sprintf("RD difusa: %.3f  IC robusto [%.3f, %.3f]\n", r$coef[1], r$ci[3, 1], r$ci[3, 2]))
# Bloque 3. La visita, asignada aleatoriamente entre los elegibles
e <- subset(d, elegible == 1)
for (v in c("estrato_alto", "puntaje", "beca", "matricula")) print(rob(lm(reformulate("visita", v), e), "visita"))
vi <- ivreg(matricula ~ beca | visita, data = e); rob(vi, "beca", "HC0")
# Bloque 4. Los parametros verdaderos (solo en la simulacion; el CSV usa puntaje redondeado)
mean(d$efecto); mean(d$efecto[d$beca == 1])
mean(d$efecto[abs(d$puntaje - 60) < 1]); mean(d$efecto[abs(d$puntaje - 55) < 1])
