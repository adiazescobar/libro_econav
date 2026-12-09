# Sesion 28. Como revisar una regresion discontinua. Lee F28_rd.csv (exportado por F28_revisar_rd.do) y reproduce los bloques 1-5.
# Requiere pip install rdrobust rddensity.
import pandas as pd
from rdrobust import rdrobust
from rddensity import rddensity
d = pd.read_csv("F28_rd.csv")

# Bloque 1. rdrobust en el mundo limpio: ventana escogida con un criterio y su intervalo
print(rdrobust(d.matricula, d.puntaje, c=60))
print(rdrobust(d.matricula, d.puntaje, c=60, h=10, kernel="uniform"))
# Bloque 2. Cuantos estudiantes hay a cada lado: la densidad
print(rddensity(d.puntaje, c=60).test)
print(rddensity(d.puntaje_m, c=60).test)
# Bloque 3. Caracteristicas previas en el umbral: no deberian saltar
for v in ["privado", "educ_madre"]:
    print(rdrobust(d[v], d.puntaje, c=60))
    print(rdrobust(d[v], d.puntaje_m, c=60))
# Bloque 4. El efecto en el mundo manipulado
print(rdrobust(d.matricula_m, d.puntaje_m, c=60))
# Bloque 5. Umbrales falsos en el mundo limpio
a, b = d[d.puntaje < 60], d[d.puntaje >= 60]
print(rdrobust(a.matricula, a.puntaje, c=50))
print(rdrobust(b.matricula, b.puntaje, c=70))
