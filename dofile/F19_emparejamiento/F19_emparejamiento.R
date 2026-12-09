# Sesion 19. Emparejamiento exacto. Lee F19_emparejamiento.csv (lo exporta F19_emparejamiento.do) y reproduce los bloques 1-7.
# El error estandar de teffects (Abadie-Imbens) solo lo da Stata.
library(sandwich); library(lmtest)
d <- read.csv("F19_emparejamiento.csv")
robusto <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))
att_celdas <- function(y, D) {
  # diferencia de medias dentro de cada celda educ x mujer, promediada con el numero de inscritos
  celda <- paste(d$educ, d$mujer)
  m1 <- tapply(d[[y]][d[[D]] == 1], celda[d[[D]] == 1], mean)
  m0 <- tapply(d[[y]][d[[D]] == 0], celda[d[[D]] == 0], mean)
  n1 <- table(celda[d[[D]] == 1])
  ok <- intersect(names(m1), names(m0))   # celdas con inscritos y con pareja
  dif <- m1[ok] - m0[ok]
  list(tabla = round(cbind(empleo0 = m0[ok], empleo1 = m1[ok], n1 = n1[ok], dif), 4),
       att = sum(dif * n1[ok]) / sum(n1[ok]))
}
# Bloque 1: quien se inscribe y la comparacion ingenua
print(round(tapply(d$d, list(d$educ, d$mujer), mean), 2))
print(robusto(lm(empleo ~ d, d))["d", ])
# Bloque 2: balance
print(round(prop.table(table(d$educ, d$d), 2), 4)); print(round(prop.table(table(d$mujer, d$d), 2), 4))
# Bloques 3 y 4: dentro de celdas (la celda sin inscritos queda por fuera)
a <- att_celdas("empleo", "d"); print(a$tabla); cat("ATT emparejamiento exacto:", round(a$att, 4), "\n")
# Bloque 5: regresion con celdas y sus pesos
d$celda <- interaction(d$educ, d$mujer)
print(robusto(lm(empleo ~ d + celda, d))["d", ])
p <- tapply(d$d, d$celda, mean); n <- table(d$celda)
print(round(cbind(peso_att = n * p / sum(n * p), peso_reg = n * p * (1 - p) / sum(n * p * (1 - p))), 4))
# Bloque 6: con edad exacta y municipio
k <- interaction(d$educ, d$mujer, d$edad, d$muni, drop = TRUE)
nc <- ave(1 - d$d, k, FUN = sum)
cat("celdas:", nlevels(k), " inscritos sin pareja:", sum(d$d == 1 & nc == 0), "\n")
# Bloque 7: escenario B (motivacion no observada)
print(robusto(lm(empleoB ~ dB, d))["dB", ])
cat("ATT emparejamiento exacto B:", round(att_celdas("empleoB", "dB")$att, 4), "\n")
