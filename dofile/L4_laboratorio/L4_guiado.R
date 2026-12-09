# Laboratorio 4: la Beca Talento y la universidad cerca (caso ficticio). Variables instrumentales y regresion discontinua.
# Primera hora con la base de ejemplo; en la segunda, cambie "ejemplo" por su version (por ejemplo, v07).
# Antes: source("instalar_paquetes.R")
library(rdrobust); library(rddensity); library(AER)
d <- read.csv("beca_universidad_ejemplo.csv")
ver <- function(r) cat(sprintf("efecto %8.4f  IC robusto [%8.4f, %8.4f]  p robusto %6.4f  h %5.2f\n",
  r$coef[1], r$ci[3, 1], r$ci[3, 2], r$pv[3], r$bws[1, 1]))
rob <- function(m, t = "HC1") coeftest(m, vcov = vcovHC(m, type = t))

# Paso 1. La base y la regla: proporcion con beca bajo y desde 60
nrow(d); d$elegible <- as.numeric(d$puntaje >= 60)
prop.table(table(d$elegible, d$beca), 1)
# Paso 2. Regresion discontinua difusa en 60: primera etapa, forma reducida y efecto
ver(rdrobust(d$beca, d$puntaje, c = 60))
ver(rdrobust(d$matricula, d$puntaje, c = 60))
ver(rdrobust(d$matricula, d$puntaje, c = 60, fuzzy = d$beca))
# Paso 3. Revisar la regresion discontinua: densidad, una caracteristica previa y un umbral falso
t <- rddensity(d$puntaje, c = 60)$test; cat(sprintf("densidad: T %6.3f  p %6.4f\n", t$t_jk, t$p_jk))
ver(rdrobust(d$privado, d$puntaje, c = 60))
a <- subset(d, puntaje < 60); ver(rdrobust(a$matricula, a$puntaje, c = 50))
# Paso 4. Variables instrumentales: la universidad cerca como instrumento de la matricula
rob(lm(ingreso ~ matricula + urbano, d))
fs <- lm(matricula ~ cerca + urbano, d); rob(fs); cat("F de la primera etapa:", rob(fs)["cerca", 3]^2, "\n")
rob(lm(ingreso ~ cerca + urbano, d))
vi <- ivreg(ingreso ~ matricula + urbano | cerca + urbano, data = d); rob(vi, "HC0")
# Paso 5. Sin el control urbano: el instrumento y urbano estan relacionados
rob(lm(cerca ~ urbano, d))
vi0 <- ivreg(ingreso ~ matricula | cerca, data = d); rob(vi0, "HC0")
