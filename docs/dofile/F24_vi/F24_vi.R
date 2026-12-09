# Sesion 24. Variables instrumentales. Lee F24_vi.csv (exportado por F24_vi.do) y reproduce los bloques 1-6.
library(AER); library(sandwich); library(lmtest)
d <- read.csv("F24_vi.csv")
rob <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))

# Bloque 1. MCO. Solo porque simulamos podemos ver la motivacion
tapply(d$motivado, d$d, mean)
rob(lm(empleo ~ d, d)); rob(lm(empleo ~ d + urbano, d))
# Bloque 2. Primera etapa
pe <- lm(d ~ cerca + urbano, d); rob(pe)
cat("F de la primera etapa =", round(coef(pe)["cerca"]^2 / vcovHC(pe, type = "HC1")["cerca", "cerca"], 1), "\n")
# Bloque 3. Forma reducida
fr <- lm(empleo ~ cerca + urbano, d); rob(fr)
# Bloque 4. VI = forma reducida / primera etapa; ivregress robust usa HC0
cat("forma reducida / primera etapa =", round(coef(fr)["cerca"] / coef(pe)["cerca"], 4), "\n")
vi <- ivreg(empleo ~ d + urbano | cerca + urbano, data = d); coeftest(vi, vcov = vcovHC(vi, type = "HC0"))
# Bloque 5. Sin controlar por lo urbano
round(100 * prop.table(table(d$urbano, d$cerca), 1), 2)
vi0 <- ivreg(empleo ~ d | cerca, data = d); coeftest(vi0, vcov = vcovHC(vi0, type = "HC0"))
# Bloque 6. Dos etapas a mano: mismo coeficiente, error estandar equivocado
d$dhat <- fitted(pe); rob(lm(empleo ~ dhat + urbano, d))
