# F10_jardin.py
# Sesion 10: el jardin con incumplimiento. Lee F10_jardin.csv (300 madres).
# cupo = 1 si se le asigno aleatoriamente un cupo; usa = 1 si usa un jardin;
# empleo = 1 si trabaja a los seis meses; abuela = 1 si vive con una abuela que puede cuidar al nino.

# %%
import pandas as pd
import statsmodels.formula.api as smf

d = pd.read_csv("F10_jardin.csv")

# %% 1. Comparacion por uso (as-treated): no es un efecto causal
print(smf.ols("empleo ~ usa", data=d).fit(cov_type="HC1").summary().tables[1])

# %% 2. El ITT: efecto de asignar el cupo
m_itt = smf.ols("empleo ~ cupo", data=d).fit(cov_type="HC1")
print(m_itt.summary().tables[1])
itt = m_itt.params["cupo"]

# %% 3. La primera etapa
m_fe = smf.ols("usa ~ cupo", data=d).fit(cov_type="HC1")
print(m_fe.summary().tables[1])
fe = m_fe.params["cupo"]

# %% 4. El cociente de Wald: el LATE
print(f"LATE = ITT / primera etapa = {itt / fe:.3f}")

# %% 5. Cuantas son de cada tipo
pi_s = d.loc[d.cupo == 0, "usa"].mean()
pi_n = 1 - d.loc[d.cupo == 1, "usa"].mean()
print(f"Siempre: {pi_s:.2f}   Nunca: {pi_n:.2f}   Cumplidoras: {1 - pi_s - pi_n:.2f}")

# %% 6. Como son: proporcion que vive con abuela
print(f"Siempre: {d.loc[(d.cupo == 0) & (d.usa == 1), 'abuela'].mean():.2f}   "
      f"Nunca: {d.loc[(d.cupo == 1) & (d.usa == 0), 'abuela'].mean():.2f}")
au = d.abuela * d.usa
print(f"Cumplidoras que viven con abuela: {(au[d.cupo == 1].mean() - au[d.cupo == 0].mean()) / fe:.2f}")

# %% 7. Tabla de promedios por cupo y uso
print(d.groupby(["cupo", "usa"]).agg(n=("id", "size"), empleo=("empleo", "mean"), abuela=("abuela", "mean")))
