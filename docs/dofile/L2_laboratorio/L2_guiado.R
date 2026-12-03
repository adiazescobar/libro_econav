# Laboratorio de la unidad (sesion 13): evaluar Ruta Empleo. Caso ficticio.
# Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
# Paquetes: sandwich y lmtest (instalar_paquetes.R).
library(sandwich); library(lmtest)
v <- "ejemplo"
agrupado <- function(m, d) coeftest(m, vcov = vcovCL(m, cluster = ~barrio, type = "HC1"))

# Paso 1. Abrir las dos bases y pegar el acta a cada joven
acta <- read.csv(paste0("acta_asignacion_", v, ".csv"))
d <- merge(read.csv(paste0("ruta_empleo_", v, ".csv")), acta, by = "barrio")
cat(nrow(d), "jóvenes en", length(unique(d$barrio)), "barrios\n")

# Paso 2. Acta frente a registro: barrio por barrio
b <- aggregate(cbind(asignado, tratamiento) ~ barrio, d, max)
print(table(asignado = b$asignado, registro = b$tratamiento))
print(b[b$asignado != b$tratamiento, ])

# Paso 3. Balance de la linea de base (errores agrupados por barrio)
for (x in c("edad", "mujer", "educ", "empleo_base")) {
  print(agrupado(lm(reformulate("asignado", x), d))["asignado", ])
}

# Paso 4. Efecto de la oferta (ITT) con errores agrupados; con el registro; sin agrupar
e <- subset(d, respondio == 1)
itt <- lm(empleo ~ asignado, e); print(agrupado(itt))
print(agrupado(lm(empleo ~ tratamiento, e)))
print(coeftest(itt, vcov = vcovHC(itt, type = "HC1")))

# Paso 5. Primera etapa y LATE (Wald: ITT / primera etapa)
fs <- lm(participo ~ asignado, d); print(agrupado(fs))
cat("LATE =", coef(itt)["asignado"] / coef(lm(participo ~ asignado, e))["asignado"], "\n")
# Con la primera etapa entre quienes respondieron (la misma muestra del ITT), como ivregress

# Paso 6. Atricion: tasas por grupo y cotas de Lee (resultado 0/1)
print(agrupado(lm(respondio ~ asignado, d)))
q1 <- mean(d$respondio[d$asignado == 1]); q0 <- mean(d$respondio[d$asignado == 0])
p <- (q1 - q0) / q1
m1 <- mean(e$empleo[e$asignado == 1]); m0 <- mean(e$empleo[e$asignado == 0])
cat("p =", p, " Lee: [", max(0, m1 - p) / (1 - p) - m0, ";", min(1, m1 / (1 - p)) - m0, "]\n")

# Paso 7. Dos trampas
print(agrupado(lm(empleo ~ participo, e)))
print(agrupado(lm(empleo ~ asignado + cv_actualizado, e)))
