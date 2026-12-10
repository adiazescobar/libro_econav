# Sesion 31. Revisar un informe con las cuatro preguntas. Lee F31_primer_empleo.csv (exportado por F31_informe.do).
# Requiere install.packages(c("AER", "sandwich")). El bloque 6 necesita variables que solo existen en la simulacion: solo en el do-file.
library(AER); library(sandwich)
d <- read.csv("F31_primer_empleo.csv")
rob <- function(m, v) coeftest(m, vcov = vcovHC(m, type = "HC1"))[v, 1:2]
clu <- function(m, v) coeftest(m, vcov = vcovCL(m, cluster = ~municipio, type = "HC1"))[v, 1:2]

# Bloque 1. Lo que dice el informe (afirmacion A): participantes frente a no participantes
rob(lm(empleo ~ participa, d), "participa")
# Bloque 2. La comparacion que permite la asignacion aleatoria: municipios con y sin oferta
clu(lm(educ ~ oferta, d), "oferta")
rob(lm(empleo ~ oferta, d), "oferta")
clu(lm(empleo ~ oferta, d), "oferta")
# Bloque 3. Participar: ITT dividido por cuanto sube la participacion (afirmacion B)
clu(lm(participa ~ oferta, d), "oferta")
vi <- ivreg(empleo ~ participa | oferta, data = d)
coeftest(vi, vcov = vcovCL(vi, cluster = ~municipio, type = "HC0", cadjust = TRUE))["participa", 1:2]
# Bloque 4. Salario entre quienes trabajan (afirmacion C)
s <- subset(d, empleo == 1)
rob(lm(salario ~ oferta, s), "oferta")
clu(lm(salario ~ oferta, s), "oferta")
# Bloque 5. Cotas de Lee: suponer que la oferta no saca a nadie del empleo
q1 <- mean(d$empleo[d$oferta == 1]); q0 <- mean(d$empleo[d$oferta == 0])
p <- (q1 - q0) / q1; m0 <- mean(s$salario[s$oferta == 0])
w1 <- s$salario[s$oferta == 1]
c <- quantile(w1, c(p, 1 - p), type = 2)
cat(sprintf("Recortar %.3f. Lee: [%.0f, %.0f]\n", p, mean(w1[w1 <= c[2]]) - m0, mean(w1[w1 >= c[1]]) - m0))
