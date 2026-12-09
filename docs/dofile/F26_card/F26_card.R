# Sesion 26. Variables instrumentales con datos reales (Card, 1995). Lee card.dta de su fuente (libro de Wooldridge) y reproduce los bloques 1-6.
library(AER); library(sandwich); library(lmtest)
d <- as.data.frame(haven::zap_labels(haven::read_dta("http://fmwww.bc.edu/ec-p/data/wooldridge/card.dta")))
X <- "exper + expersq + black + south + smsa + reg661 + reg662 + reg663 + reg664 + reg665 + reg666 + reg667 + reg668 + smsa66"
f <- function(...) as.formula(paste(...))
rob <- function(m, v) coeftest(m, vcov = vcovHC(m, type = "HC1"))[v, ]

# Bloque 1. Datos y MCO
summary(d[, c("lwage", "educ", "nearc4")])
rob(lm(lwage ~ educ, d), "educ"); rob(lm(f("lwage ~ educ +", X), d), "educ")
# Bloque 2. Primera etapa
pe <- lm(f("educ ~ nearc4 +", X), d); rob(pe, "nearc4")
cat("F =", round(coef(pe)["nearc4"]^2 / vcovHC(pe, type = "HC1")["nearc4", "nearc4"], 2), "\n")
# Bloque 3. Forma reducida
fr <- lm(f("lwage ~ nearc4 +", X), d); rob(fr, "nearc4")
# Bloque 4. VI (ivregress robust usa HC0)
cat("forma reducida / primera etapa =", round(coef(fr)["nearc4"] / coef(pe)["nearc4"], 4), "\n")
vi <- ivreg(f("lwage ~ educ +", X, "| nearc4 +", X), data = d); coeftest(vi, vcov = vcovHC(vi, type = "HC0"))["educ", ]
# Bloque 5. Sin controles
vi0 <- ivreg(lwage ~ educ | nearc4, data = d); coeftest(vi0, vcov = vcovHC(vi0, type = "HC0"))["educ", ]
# Bloque 6. Balance del instrumento
for (v in c("IQ", "KWW", "fatheduc", "motheduc")) {
  cat("-----", v, "-----\n")
  print(rbind(sin = rob(lm(f(v, "~ nearc4"), d), "nearc4"), con = rob(lm(f(v, "~ nearc4 +", X), d), "nearc4")))
}
