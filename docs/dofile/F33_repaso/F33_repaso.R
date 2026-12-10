# Sesion 33. Repaso: Tutorias Ya. Lee F33_tutorias.csv (exportado por F33_repaso.do) y reproduce los bloques 1-5.
# Requiere install.packages(c("sandwich", "lmtest", "rdrobust", "rddensity")). El bloque 6 usa la calidad y el choque: solo en el do-file.
library(sandwich); library(lmtest); library(rdrobust); library(rddensity)
d <- read.csv("F33_tutorias.csv"); d$post <- as.numeric(d$anio >= 2025)
clu <- function(m) coeftest(m, vcov = vcovCL(m, cluster = ~colegio, type = "HC1"))

# Bloque 1. Diferencias en diferencias 2x2: 2024 frente a 2025
clu(lm(puntaje ~ tutoria * post, subset(d, anio %in% c(2024, 2025))))["tutoria:post", 1:2]
# Bloque 2. Estudio de eventos: cada ano frente a 2024
d$f <- relevel(factor(d$anio), ref = "2024")
es <- clu(lm(puntaje ~ f * tutoria, d)); es[grep(":tutoria", rownames(es)), 1:2]
# Bloque 3. Promedios por grupo y ano
round(tapply(d$puntaje, list(d$anio, d$tutoria), mean), 1)
# Bloque 4. Diferencias en diferencias con base 2021-2023
clu(lm(puntaje ~ tutoria * post, subset(d, anio != 2024 & anio <= 2025)))["tutoria:post", 1:2]
# Bloque 5. Regresion discontinua en 2025
r <- subset(d, anio == 2025); r$brecha <- 50 - r$p2024
rd <- rdrobust(r$puntaje, r$brecha, c = 0)
cat(sprintf("RD: %.3f  IC robusto [%.3f, %.3f]  h = %.2f\n", rd$coef[1], rd$ci[3, 1], rd$ci[3, 2], rd$bws[1, 1]))
summary(rddensity(r$brecha, c = 0))
