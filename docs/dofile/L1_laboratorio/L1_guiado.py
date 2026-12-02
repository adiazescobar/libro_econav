# Laboratorio de fundamentos, primera hora: del CSV al resultado (Python).
# Datos de ejemplo con la misma estructura que los de la clase.
# Los mismos siete pasos estan en L1_guiado.do y L1_guiado.R.
# Requiere: pip install pandas statsmodels ipykernel
# En VS Code: cada bloque que empieza con "# %%" es una celda. Haga clic en "Run Cell"
# encima del bloque (o Shift+Enter dentro de el) y el resultado sale en la ventana interactiva.
# %% 0. Cargar las librerias
import pandas as pd
import statsmodels.formula.api as smf

# %% 1. Abrir el CSV y mirarlo
d = pd.read_csv("palabras_ejemplo.csv")
print(d.info())
print(d.head(5))
print(d.D.value_counts())

# %% 2. Preparar: letras a numeros
d["lib"] = d.libros.map({"a": 0, "b": 1, "c": 2, "d": 3})
d["econ"] = d.economia
d["ok_exiguo"] = (d.r_exiguo == "a").astype(int)
print(pd.crosstab(d.libros, d.lib))

# %% 3. Promedios por grupo y su diferencia
print(d.groupby("D").aciertos.agg(["count", "mean", "std"]))
m1, m0 = d.aciertos[d.D == 1].mean(), d.aciertos[d.D == 0].mean()
print("diferencia lista - texto =", m1 - m0)

# %% 4. La regresion es la diferencia; beta = Cov(D,y)/Var(D) (sesion 1)
m = smf.ols("aciertos ~ D", d).fit()
print(m.params)
print("Cov(D,y)/Var(D) =", d.D.cov(d.aciertos) / d.D.var())

# %% 5. Errores estandar: clasico y robusto (sesion 5)
print(m.summary().tables[1])                                                    # clasico
print(smf.ols("aciertos ~ D", d).fit(cov_type="HC1", use_t=True).summary().tables[1])  # robusto

# %% 6. Balance: una por una y conjunta (sesion 7)
rob = dict(cov_type="HC1", use_t=True)
print(smf.ols("lib ~ D", d).fit(**rob).summary().tables[1])
print(smf.ols("econ ~ D", d).fit(**rob).summary().tables[1])
print(smf.ols("D ~ lib + econ", d).fit(**rob).f_test("lib = 0, econ = 0"))

# %% 7. Controles de antes; no controlar por algo que el tratamiento afecta (sesion 3)
print(smf.ols("aciertos ~ D + lib + econ", d).fit(**rob).summary().tables[1])
print(smf.ols("aciertos ~ D + lib + econ + ok_exiguo", d).fit(**rob).summary().tables[1])
