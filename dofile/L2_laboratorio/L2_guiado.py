# Laboratorio de la unidad (sesion 14): evaluar Ruta Empleo. Caso ficticio.
# Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
# En VS Code, cada bloque "# %%" tiene encima "Run Cell". Paquetes: requirements.txt
# %%
import pandas as pd, statsmodels.formula.api as smf
v = "ejemplo"
def agrupado(formula, datos):
    return smf.ols(formula, datos).fit(cov_type="cluster", cov_kwds={"groups": datos["barrio"]}, use_t=True)

# %% Paso 1. Abrir las dos bases y pegar el acta a cada joven
acta = pd.read_csv(f"acta_asignacion_{v}.csv")
d = pd.read_csv(f"ruta_empleo_{v}.csv").merge(acta, on="barrio", validate="m:1")
print(len(d), "jóvenes en", d.barrio.nunique(), "barrios")

# %% Paso 2. Acta frente a registro: barrio por barrio
b = d.groupby("barrio")[["asignado", "tratamiento"]].max()
print(pd.crosstab(b.asignado, b.tratamiento))
print(b[b.asignado != b.tratamiento])

# %% Paso 3. Balance de la linea de base (errores agrupados por barrio)
for x in ["edad", "mujer", "educ", "empleo_base"]:
    r = agrupado(f"{x} ~ asignado", d)
    print(x, round(r.params["asignado"], 4), round(r.bse["asignado"], 4), round(r.pvalues["asignado"], 3))

# %% Paso 4. Efecto de la oferta (ITT) con errores agrupados; con el registro; sin agrupar
# empleo está vacío para quienes no respondieron: todo se calcula entre los encontrados
e = d[d.respondio == 1].copy()
print(agrupado("empleo ~ asignado", e).summary().tables[1])
print(agrupado("empleo ~ tratamiento", e).summary().tables[1])
print(smf.ols("empleo ~ asignado", e).fit(cov_type="HC1", use_t=True).summary().tables[1])

# %% Paso 5. Primera etapa y LATE (Wald: ITT / primera etapa), en la misma muestra del ITT
print(agrupado("participo ~ asignado", e).summary().tables[1])
itt = smf.ols("empleo ~ asignado", e).fit().params["asignado"]
fs_e = smf.ols("participo ~ asignado", e).fit().params["asignado"]
print("LATE =", round(itt / fs_e, 4))
# Referencia: primera etapa en toda la muestra
print(agrupado("participo ~ asignado", d).summary().tables[1])

# %% Paso 6. Atricion: tasas por grupo y cotas de Lee (resultado 0/1)
print(agrupado("respondio ~ asignado", d).summary().tables[1])
q1, q0 = d[d.asignado == 1].respondio.mean(), d[d.asignado == 0].respondio.mean()
p = (q1 - q0) / q1
m1, m0 = e[e.asignado == 1].empleo.mean(), e[e.asignado == 0].empleo.mean()
print("p =", round(p, 4), " Lee: [", round(max(0, m1 - p) / (1 - p) - m0, 4), ";", round(min(1, m1 / (1 - p)) - m0, 4), "]")

# %% Paso 7. Dos trampas
print(agrupado("empleo ~ participo", e).summary().tables[1])
print(agrupado("empleo ~ asignado + cv_actualizado", e).summary().tables[1])
