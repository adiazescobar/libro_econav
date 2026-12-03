# F10_jardin.R
# Sesion 10: el jardin con incumplimiento. Lee F10_jardin.csv (300 madres).
# cupo = 1 si se le asigno aleatoriamente un cupo; usa = 1 si usa un jardin;
# empleo = 1 si trabaja a los seis meses; abuela = 1 si vive con una abuela que puede cuidar al nino.
library(sandwich); library(lmtest)
d <- read.csv("F10_jardin.csv")
rob <- function(m) coeftest(m, vcov = vcovHC(m, type = "HC1"))

# 1. Comparacion por uso (as-treated): no es un efecto causal
rob(lm(empleo ~ usa, data = d))

# 2. El ITT: efecto de asignar el cupo
m_itt <- lm(empleo ~ cupo, data = d); rob(m_itt)
itt <- coef(m_itt)["cupo"]

# 3. La primera etapa
m_fe <- lm(usa ~ cupo, data = d); rob(m_fe)
fe <- coef(m_fe)["cupo"]

# 4. El cociente de Wald: el LATE
cat(sprintf("LATE = ITT / primera etapa = %.3f\n", itt / fe))

# 5. Cuantas son de cada tipo
pi_s <- mean(d$usa[d$cupo == 0]); pi_n <- 1 - mean(d$usa[d$cupo == 1])
cat(sprintf("Siempre: %.2f   Nunca: %.2f   Cumplidoras: %.2f\n", pi_s, pi_n, 1 - pi_s - pi_n))

# 6. Como son: proporcion que vive con abuela
cat(sprintf("Siempre: %.2f   Nunca: %.2f\n", mean(d$abuela[d$cupo == 0 & d$usa == 1]), mean(d$abuela[d$cupo == 1 & d$usa == 0])))
au <- d$abuela * d$usa
cat(sprintf("Cumplidoras que viven con abuela: %.2f\n", (mean(au[d$cupo == 1]) - mean(au[d$cupo == 0])) / fe))

# 7. Tabla de promedios por cupo y uso
aggregate(cbind(n = 1, empleo, abuela) ~ cupo + usa, data = d, FUN = function(x) if (all(x == 1)) length(x) else mean(x))
