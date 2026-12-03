# Sesion 7. Que hace la asignacion aleatoria. Lee F7_azar.csv (lo exporta F7_azar.do) y reproduce sus cifras.
# vocab: vocabulario previo (nadie lo mide). y0, y1: aciertos sin y con la lista (en la simulacion se ven los dos).
import pandas as pd
import matplotlib.pyplot as plt

d = pd.read_csv("F7_azar.csv")
ate = (d.y1 - d.y0).mean()
print(f"ATE = {ate:.3f}")
fig, ax = plt.subplots(1, 2, figsize=(10, 4), sharey=True)
for k, e in enumerate(["elige", "azar"]):
    D = d[f"d_{e}"]
    y = D * d.y1 + (1 - D) * d.y0
    print(f"\n== Escenario: {e} ==")
    print(d.groupby(D)[["vocab", "y0"]].mean().round(3))
    print(f"Con-sin = {y[D == 1].mean() - y[D == 0].mean():.3f}   ATE = {ate:.3f}")
    print(f"Sesgo de seleccion = {d.y0[D == 1].mean() - d.y0[D == 0].mean():.3f}")
    print(f"Cov(D, vocab) = {D.cov(d.vocab):.3f}")
    d.vocab[D == 0].plot.kde(ax=ax[k], color="navy", label="Texto")
    d.vocab[D == 1].plot.kde(ax=ax[k], color="darkorange", label="Lista")
    ax[k].set_title(e); ax[k].set_xlabel("Vocabulario previo"); ax[k].legend()
plt.show()
