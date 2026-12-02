# Laboratorio de fundamentos, primera hora: del CSV al resultado (R).
# Datos de ejemplo con la misma estructura que los de la clase.
# Los mismos siete pasos estan en L1_guiado.do y L1_guiado.py.
# En VS Code: ponga el cursor en una linea (o seleccione varias) y pulse Ctrl+Enter
# (Cmd+Enter en Mac). La linea se envia a la terminal de R, abajo.
# Primera vez: corra instalar_paquetes.R
library(sandwich)
library(lmtest)

# ---- 1. Abrir el CSV y mirarlo ----
d <- read.csv("palabras_ejemplo.csv")
str(d)
head(d, 5)
table(d$D)

# ---- 2. Preparar: letras a numeros ----
d$lib <- match(d$libros, c("a", "b", "c", "d")) - 1
d$econ <- d$economia
d$ok_exiguo <- as.numeric(d$r_exiguo == "a")
table(d$libros, d$lib)

# ---- 3. Promedios por grupo y su diferencia ----
aggregate(aciertos ~ D, d, function(x) c(n = length(x), media = mean(x), de = sd(x)))
m1 <- mean(d$aciertos[d$D == 1]); m0 <- mean(d$aciertos[d$D == 0])
m1 - m0

# ---- 4. La regresion es la diferencia; beta = Cov(D,y)/Var(D) (sesion 1) ----
m <- lm(aciertos ~ D, d)
coef(m)
cov(d$D, d$aciertos) / var(d$D)

# ---- 5. Errores estandar: clasico y robusto (sesion 5) ----
coeftest(m)                                        # clasico
coeftest(m, vcov = vcovHC(m, type = "HC1"))        # robusto, como vce(robust) de Stata
coefci(m, vcov. = vcovHC(m, type = "HC1"))         # intervalo de 95%

# ---- 6. Balance: una por una y conjunta (sesion 7) ----
coeftest(lm(lib ~ D, d), vcov = vcovHC, type = "HC1")
coeftest(lm(econ ~ D, d), vcov = vcovHC, type = "HC1")
b <- lm(D ~ lib + econ, d)
waldtest(b, vcov = vcovHC(b, type = "HC1"), test = "F")

# ---- 7. Controles de antes; no controlar por algo que el tratamiento afecta (sesion 3) ----
mx <- lm(aciertos ~ D + lib + econ, d)
coeftest(mx, vcov = vcovHC(mx, type = "HC1"))
mb <- lm(aciertos ~ D + lib + econ + ok_exiguo, d)
coeftest(mb, vcov = vcovHC(mb, type = "HC1"))
