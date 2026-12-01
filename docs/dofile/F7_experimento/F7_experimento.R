# Sesion 7. Analisis del experimento de palabras (mismo CSV que lee F7_experimento.do).
# D = 1: lista con definiciones; D = 0: texto que usa las palabras. Resultado: aciertos (0 a 6).
# Requiere: install.packages("sandwich"); install.packages("lmtest")
library(sandwich); library(lmtest)
d <- read.csv("F7_experimento.csv", check.names = FALSE)
names(d) <- c("usuario", "nombre", "libros_r", "econ_r", paste0("p", 1:6), "D", "aciertos")
d$libros <- match(d$libros_r, c("a", "b", "c", "d")) - 1
d$econ <- as.numeric(d$econ_r == "a")
table(d$D)

# 1. Balance
t.test(libros ~ D, data = d, var.equal = TRUE)
t.test(econ ~ D, data = d, var.equal = TRUE)
m0 <- lm(D ~ libros + econ, data = d)
waldtest(m0, lm(D ~ 1, data = d), vcov = vcovHC(m0, type = "HC1"), test = "F")  # prueba conjunta

# 2. El efecto
aggregate(aciertos ~ D, data = d, mean)
coeftest(m1 <- lm(aciertos ~ D, data = d), vcov = vcovHC(m1, type = "HC1"))
coeftest(m2 <- lm(aciertos ~ D + libros + econ, data = d), vcov = vcovHC(m2, type = "HC1"))
