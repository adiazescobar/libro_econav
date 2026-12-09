# Sesion 22. Controles sinteticos. Lee F22_sinteticos.csv (lo exporta F22_sinteticos.do) y reproduce los bloques 1-4.
# Los pesos minimizan el error al cuadrado de 2008-2018 con pesos no negativos que suman 1. Como synth, cada anio se divide
# antes por su desviacion estandar entre los 21 departamentos (customV iguales).
library(quadprog)
d <- read.csv("F22_sinteticos.csv")
m <- d[d$montana == 1, ]
# Bloque 1. Antes y despues en Montana
cat("Montana antes-despues:", round(mean(m$ocup[m$post == 1]) - mean(m$ocup[m$post == 0]), 2), "\n")
# Bloque 2. Diferencias en diferencias contra el promedio de los 20
cat("DiD:", round(coef(lm(ocup ~ montana * post, d))["montana:post"], 4), "\n")
Y <- reshape(d[, c("id", "anio", "ocup")], idvar = "anio", timevar = "id", direction = "wide")
Y <- Y[order(Y$anio), ]; anios <- Y$anio
y1 <- Y$ocup.1; Y0 <- as.matrix(Y[, setdiff(names(Y), c("anio", "ocup.1"))])
print(round(data.frame(anio = anios, brecha = y1 - rowMeans(Y0)), 2), row.names = FALSE)
# Bloque 3. Control sintetico
pre <- anios <= 2018; J <- ncol(Y0)
sdv <- apply(cbind(y1, Y0)[pre, ], 1, sd); Z0 <- Y0[pre, ] / sdv; z1 <- y1[pre] / sdv
D <- crossprod(Z0) + diag(1e-10, J)
s <- solve.QP(D, crossprod(Z0, z1), cbind(rep(1, J), diag(J)), c(1, rep(0, J)), meq = 1)
w <- setNames(round(pmax(s$solution, 0), 3), sub("ocup.", "", colnames(Y0)))   # synth arma la serie con los pesos a tres decimales
print(round(w[w > 0.001], 3))
# Bloque 4. Brecha antes y despues
sint <- drop(Y0 %*% w); brecha <- y1 - sint
print(round(data.frame(anio = anios, montana = y1, sintetica = sint, brecha = brecha), 2), row.names = FALSE)
cat("RMSPE antes:", round(sqrt(mean(brecha[pre]^2)), 3), "  brecha promedio 2019-2024:", round(mean(brecha[!pre]), 2), "\n")
