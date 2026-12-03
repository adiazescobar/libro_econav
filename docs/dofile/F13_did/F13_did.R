# Sesion 13. Diferencias en diferencias. Lee F13_did.csv (lo exporta F13_did.do) y reproduce los bloques 1-5.
library(sandwich); library(lmtest)
d <- read.csv("F13_did.csv")
med <- function(y, g, trat, a) mean(d[[y]][d[[g]] == trat & d$anio == a])
# Bloque 1 y 2
t1 <- med("yA", "dA", 1, 2019); t0 <- med("yA", "dA", 1, 2017)
c1 <- med("yA", "dA", 0, 2019); c0 <- med("yA", "dA", 0, 2017)
cat(sprintf("Medias: sin programa %.2f -> %.2f; con programa %.2f -> %.2f\n", c0, c1, t0, t1))
cat(sprintf("Con-sin 2019 %.2f; antes-despues %.2f; DiD %.2f\n", t1 - c1, t1 - t0, (t1 - t0) - (c1 - c0)))
# Bloque 3: regresion con interaccion, errores agrupados por municipio
s <- subset(d, anio %in% c(2017, 2019))
r <- lm(yA ~ dA * post, s)
# CR1 con G - 1 = 199 grados de libertad, como Stata y Python
print(coeftest(r, vcov = vcovCL(r, cluster = ~muni, type = "HC1"), df = length(unique(s$muni)) - 1))
# Bloque 4 y 5: medias por anio y brecha
for (g in c("A", "B")) {
  a <- aggregate(d[[paste0("y", g)]], list(anio = d$anio, trat = d[[paste0("d", g)]]), mean)
  w <- reshape(a, idvar = "anio", timevar = "trat", direction = "wide")
  w$brecha <- w$x.1 - w$x.0
  print(w)
}
for (base in c(2017, 2016)) {
  s <- subset(d, anio %in% c(base, 2019))
  r <- lm(yB ~ dB * post, s)
  cat(sprintf("Escenario B, base %d: DiD %.2f (EE %.2f)\n", base, coef(r)["dB:post"],
              sqrt(vcovCL(r, cluster = ~muni, type = "HC1")["dB:post", "dB:post"])))
}
