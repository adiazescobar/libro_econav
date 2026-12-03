# Sesion 9. Estratos con probabilidades distintas (version R).
# Lee la muestra que exporta F9_estratos.do (F9_muestra.csv) y reproduce sus tres estimadores.
library(sandwich); library(lmtest)

d <- read.csv("F9_muestra.csv")

# (a) Diferencia de promedios sin instituciones
coef(lm(y ~ D, d))["D"]
# (b) Efectos fijos de institucion
fe <- lm(y ~ D + factor(inst), d)
coeftest(fe, vcov = vcovHC(fe, type = "HC1"))["D", 1:2]
# (c) ATE: diferencia dentro de cada institucion, promediada con el tamano de cada una.
#     Solo instituciones con tratados y controles.
ok <- ave(d$D, d$inst, FUN = sd) > 0
dd <- d[ok, ]
m1 <- tapply(dd$y[dd$D == 1], dd$inst[dd$D == 1], mean)
m0 <- tapply(dd$y[dd$D == 0], dd$inst[dd$D == 0], mean)
n <- table(dd$inst)
sum((m1 - m0) * n) / sum(n)

# Los pesos implicitos de los efectos fijos: n_s * p_s * (1 - p_s)
g <- aggregate(D ~ inst, d, function(x) c(n = length(x), p = mean(x)))
g <- data.frame(inst = g$inst, n = g$D[, "n"], p = g$D[, "p"])
g$peso_fe <- with(g, n * p * (1 - p) / sum(n * p * (1 - p)))
g$peso_ate <- g$n / sum(g$n)
print(round(g, 3))
