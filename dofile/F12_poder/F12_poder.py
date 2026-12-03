# Sesion 12. Poder estadistico (version Python del do-file F12_poder.do).
# La simulacion usa otro generador: sus numeros se parecen a los de Stata, no son identicos.
import numpy as np
from scipy.stats import norm
from scipy.optimize import brentq

rng = np.random.default_rng(20270304)
z = norm.ppf(.975)

def poder(p0, p1, n):  # n por grupo; formula de Stata (Pearson, dos colas)
    pb, d = (p0 + p1) / 2, abs(p1 - p0)
    s1, s0 = np.sqrt(p0 * (1 - p0) + p1 * (1 - p1)), z * np.sqrt(2 * pb * (1 - pb))
    return norm.cdf((d * np.sqrt(n) - s0) / s1) + norm.cdf((-d * np.sqrt(n) - s0) / s1)  # las dos colas

def n_grupo(p0, p1, pw=.8):
    pb, d = (p0 + p1) / 2, abs(p1 - p0)
    return int(np.ceil(((z * np.sqrt(2 * pb * (1 - pb)) + norm.ppf(pw) * np.sqrt(p0 * (1 - p0) + p1 * (1 - p1))) / d) ** 2))

# Bloque 1. Repetir el experimento 2.000 veces
R, n = 2000, 1000
y0 = rng.random((R, n)) < .55
y1 = rng.random((R, n)) < .60
b = y1.mean(1) - y0.mean(1)
se = np.sqrt(y1.var(1, ddof=1) / n + y0.var(1, ddof=1) / n)
rech = np.abs(b / se) > z
print("Efecto promedio", b.mean().round(4), " poder simulado", rech.mean())
print("Poder por formula", poder(.55, .60, 1000).round(4))
print("Efecto promedio entre los que rechazan", b[rech].mean().round(4))

# Bloque 2. N para 80% de poder
n2 = n_grupo(.55, .60); print("N =", 2 * n2, " por grupo", n2)

# Bloque 3. MDE con 2.000 personas
print("MDE =", round(brentq(lambda p1: poder(.55, p1, 1000) - .8, .551, .9) - .55, 4))

# Bloque 4. Implementacion
print("Incumplimiento (efecto 2,5 puntos): N =", 2 * n_grupo(.55, .575))
print("Atricion 20%: reclutar", int(np.ceil(2 * n2 / .8)))
deff = 1 + (20 - 1) * .05
print("Grupos de 20, rho 0,05: barrios por grupo", int(np.ceil(n2 * deff / 20)))
