# Sesion 5. Errores estandar: clasico, robusto (HC1) y agrupado (CR1), con las formulas a mano.
# Lee los CSV del curso y reproduce los errores estandar de Stata.
# Sin paquetes adicionales.

ees <- function(y, x, g = NULL) {
  X <- cbind(1, x); n <- nrow(X); K <- ncol(X)
  XtXi <- solve(t(X) %*% X)
  b <- XtXi %*% t(X) %*% y
  u <- as.vector(y - X %*% b)
  clasico <- sum(u^2) / (n - K) * XtXi                      # sigma2 (X'X)^-1
  centro  <- t(X * u^2) %*% X                               # sum u_i^2 x_i x_i'
  robusto <- n / (n - K) * XtXi %*% centro %*% XtXi         # HC1
  out <- c(b = b[2], clasico = sqrt(clasico[2, 2]), robusto = sqrt(robusto[2, 2]))
  if (!is.null(g)) {
    s <- rowsum(X * u, g)                                   # sum dentro de cada grupo de x_i u_i
    G <- nrow(s)
    agrupado <- G / (G - 1) * (n - 1) / (n - K) * XtXi %*% (t(s) %*% s) %*% XtXi  # CR1
    out <- c(out, agrupado = sqrt(agrupado[2, 2]))
  }
  out
}

# 1. Base del curso: clasico contra robusto
f1 <- read.csv("../F1_leer_regresion/F1_inscritos.csv")
ees(f1$empleo, f1$meses)   # 0,00293 y 0,00292
ees(f1$horas, f1$meses)    # 0,122 y 0,125

# 2. Barrios: 40 barrios de 25 personas, tratamiento por barrio
d <- read.csv("F5_barrios.csv")
ees(d$y, d$trat, d$barrio) # b 1,755; clasico 0,287; robusto 0,287; agrupado 0,729

# 3. 1.000 muestras: cuantas veces el IC al 95% contiene el 2
# (otro generador aleatorio: las proporciones se parecen a las de Stata, no son identicas)
set.seed(20270106)
una <- function(porpersona = FALSE) {
  barrio <- rep(1:40, each = 25)
  v <- rnorm(40, 0, 2)[barrio]
  trat <- if (porpersona) sample(rep(0:1, 500)) else sample(rep(0:1, 20))[barrio]
  y <- 10 + 2 * trat + v + rnorm(1000, 0, 4)
  e <- ees(y, trat, barrio)
  c(cubre_clasico  = abs(e["b"] - 2) <= qt(.975, 998) * e["clasico"],
    cubre_agrupado = abs(e["b"] - 2) <= qt(.975, 39)  * e["agrupado"])
}
rowMeans(replicate(1000, una()))                  # clasico cerca de 0,57; agrupado cerca de 0,95
rowMeans(replicate(1000, una(porpersona = TRUE))) # cerca de 0,95 y 0,95
