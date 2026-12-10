* Sesion 33. Repaso: Tutorias Ya (ficticio). 600 colegios, 2021-2026.
* La secretaria da tutorias desde 2025 a los colegios con puntaje menor que 50 en 2024.
* El puntaje de cada ano = calidad del colegio (fija) + un choque de ese ano (transitorio).
* Las tutorias suben el puntaje 3 puntos en 2025 y 2026. Requiere rdrobust y rddensity (ssc install). Exporta F33_tutorias.csv.
version 18
clear all
set seed 20270596
set obs 600
gen colegio = _n
gen calidad = rnormal(50, 8)
expand 6
bysort colegio: gen anio = 2020 + _n
gen puntaje = calidad + rnormal(0, 5)
bysort colegio (anio): gen p2024 = puntaje[4]
gen tutoria = p2024 < 50
replace puntaje = puntaje + 3*tutoria*(anio >= 2025)
gen post = anio >= 2025

* Bloque 1. Diferencias en diferencias 2x2: 2024 frente a 2025 (lo que hizo la secretaria)
reg puntaje i.tutoria##i.post if inlist(anio, 2024, 2025), vce(cluster colegio)

* Bloque 2. Estudio de eventos: cada ano frente a 2024
reg puntaje ib2024.anio##i.tutoria, vce(cluster colegio)

* Bloque 3. Promedios por grupo y ano
table anio tutoria, statistic(mean puntaje) nformat(%6.1f)

* Bloque 4. Diferencias en diferencias con base 2021-2023 (antes de que se escogiera a nadie)
reg puntaje i.tutoria##i.post if anio != 2024 & anio <= 2025, vce(cluster colegio)

* Bloque 5. Regresion discontinua en 2025: brecha = 50 - puntaje 2024 (positiva = recibe tutorias)
preserve
keep if anio == 2025
gen brecha = 50 - p2024
rdrobust puntaje brecha, c(0)
rddensity brecha, c(0)
restore

* Bloque 6. Lo que solo se ve en la simulacion: el choque de cada ano por grupo, y la calidad no salta en el corte
gen choque = puntaje - calidad - 3*tutoria*post
table anio tutoria, statistic(mean choque) nformat(%6.2f)

preserve
keep if anio == 2025
gen brecha = 50 - p2024
rdrobust calidad brecha, c(0)
restore
drop choque
export delimited colegio anio puntaje p2024 tutoria using F33_tutorias.csv, replace
