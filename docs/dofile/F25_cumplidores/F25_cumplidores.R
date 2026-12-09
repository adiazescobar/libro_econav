# Sesion 25. Variables instrumentales 2. Lee F25_cumplidores.csv y F25_piloto.csv (exportados por F25_cumplidores.do) y reproduce los bloques 1-5.
library(AER); library(sandwich); library(lmtest)
d <- read.csv("F25_cumplidores.csv")
rob <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))
iv <- function(f) { m <- ivreg(f, data = d); coeftest(m, vcov = vcovHC(m, type = "HC0"))["d", ] }

# Bloque 1. MCO
rob(lm(empleo ~ d + urbano, d))["d", ]
# Bloque 2. Dos primeras etapas; por motivacion solo porque simulamos
rob(lm(d ~ cerca + sms + urbano, d))
for (m in 0:1) print(rob(lm(d ~ cerca + sms + urbano, subset(d, motivado == m)))[2:3, 1:2])
# Bloque 3. VI con cada instrumento
iv(empleo ~ d + urbano | cerca + urbano)
iv(empleo ~ d + urbano + sms | cerca + urbano + sms)
iv(empleo ~ d + urbano + cerca | sms + urbano + cerca)
# Bloque 4. Los dos juntos
iv(empleo ~ d + urbano | cerca + sms + urbano)

# Bloque 5. 1.000 pilotos de 200 jovenes, solo con el recordatorio
p <- read.csv("F25_piloto.csv")
r <- do.call(rbind, lapply(split(p, p$piloto), function(x) {
  pe <- lm(d ~ sms + urbano, x); fr <- lm(empleo ~ sms + urbano, x)
  data.frame(b_vi = coef(fr)["sms"] / coef(pe)["sms"], f = (coef(pe)["sms"] / sqrt(vcov(pe)["sms", "sms"]))^2,
             b_mco = coef(lm(empleo ~ d + urbano, x))["d"])
}))
# type = 2: el mismo metodo de percentiles de Stata
round(sapply(r, quantile, c(.05, .25, .5, .75, .95), type = 2), 4)
cat("F < 10:", sum(r$f < 10), "  |VI| > 0,5:", sum(abs(r$b_vi) > .5), "\n")
round(quantile(r$b_vi[r$f >= 10], c(.05, .5, .95), type = 2), 4)
