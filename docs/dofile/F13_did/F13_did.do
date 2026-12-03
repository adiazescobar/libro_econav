* Sesion 13. Diferencias en diferencias: dos grupos, dos periodos.
* Caso ficticio: en 2018 Ruta Empleo llega a 60 de 200 municipios. No hubo asignacion aleatoria: la gobernacion eligio.
* Resultado: tasa de empleo formal juvenil del municipio (%), 2014-2019. Efecto verdadero: 3 puntos en los municipios con programa.
* Escenario A: la gobernacion eligio municipios con mas empleo (nivel distinto, misma tendencia).
* Escenario B: la gobernacion eligio los municipios cuyo empleo cayo en 2017 (caida transitoria).
* Correr desde esta carpeta: exporta F13_did.csv.
version 19
clear all
set seed 20270321
set obs 200
gen muni = _n
gen a = rnormal(0, 3)                       // lo propio de cada municipio, fijo en el tiempo
gen dA = _n <= 60                           // escenario A: los 60 primeros...
replace a = a + 8 if dA                     // ...tienen 8 puntos mas de empleo
expand 6
bysort muni: gen anio = 2013 + _n
gen post = anio >= 2018
gen choque = rnormal(0, 1.5)
* Choque transitorio de 2017 (escenario B): algunos municipios caen ese anio y se recuperan solos
gen caida = 0
bysort muni (anio): replace caida = -4 * (runiform() < .35) if anio == 2017
bysort muni: egen caida17 = min(caida)
* Escenario B: la gobernacion elige los 60 municipios (de los 200) con el empleo mas bajo en 2017; aqui nadie tiene los 8 puntos de A
gen y0B = 30 + a - 8*dA + 0.8*(anio - 2014) + choque + caida
gen tmp = y0B if anio == 2017
bysort muni: egen y17 = max(tmp)
egen rango = rank(y17) if anio == 2014, unique
bysort muni: egen r17 = max(rango)
gen dB = r17 <= 60
drop tmp rango r17
* Resultados observados (efecto de 3 puntos despues de 2018 en los municipios con programa)
gen yA = 30 + a + 0.8*(anio - 2014) + choque + 3*dA*post
gen yB = y0B + 3*dB*post
keep muni anio post dA dB yA yB

* ---------------------------------------------------------------
* Bloque 1. Las cuatro medias (escenario A, 2017 y 2019)
* ---------------------------------------------------------------
table dA anio if inlist(anio, 2017, 2019), statistic(mean yA) nformat(%5.2f)

* ---------------------------------------------------------------
* Bloque 2. Tres comparaciones
* ---------------------------------------------------------------
quietly summarize yA if dA & anio == 2019
scalar t1 = r(mean)
quietly summarize yA if dA & anio == 2017
scalar t0 = r(mean)
quietly summarize yA if !dA & anio == 2019
scalar c1 = r(mean)
quietly summarize yA if !dA & anio == 2017
scalar c0 = r(mean)
display "Con-sin en 2019:        " %6.2f t1 - c1
display "Antes-despues tratados: " %6.2f t1 - t0
display "Diferencias en diferencias: " %6.2f (t1 - t0) - (c1 - c0)

* ---------------------------------------------------------------
* Bloque 3. La regresion da lo mismo (errores agrupados por municipio)
* ---------------------------------------------------------------
reg yA i.dA##i.post if inlist(anio, 2017, 2019), vce(cluster muni)

* ---------------------------------------------------------------
* Bloque 4. Antes del programa, ¿se movian igual? (medias por anio)
* ---------------------------------------------------------------
preserve
collapse (mean) yA, by(dA anio)
reshape wide yA, i(anio) j(dA)
gen brecha = yA1 - yA0
list, noobs sep(0)
twoway (connected yA1 anio) (connected yA0 anio), xline(2017.5, lpattern(dash)) ///
    legend(order(1 "Con programa" 2 "Sin programa")) ytitle("Empleo formal juvenil (%)") xtitle("") ///
    title("Escenario A") graphregion(margin(medium)) name(gA, replace)
graph export F13_escenarioA.png, replace width(1400)
restore

* ---------------------------------------------------------------
* Bloque 5. Escenario B: la gobernacion eligio a los que cayeron en 2017
* ---------------------------------------------------------------
preserve
collapse (mean) yB, by(dB anio)
reshape wide yB, i(anio) j(dB)
gen brecha = yB1 - yB0
list, noobs sep(0)
twoway (connected yB1 anio) (connected yB0 anio), xline(2017.5, lpattern(dash)) ///
    legend(order(1 "Con programa" 2 "Sin programa")) ytitle("Empleo formal juvenil (%)") xtitle("") ///
    title("Escenario B") graphregion(margin(medium)) name(gB, replace)
graph export F13_escenarioB.png, replace width(1400)
restore
reg yB i.dB##i.post if inlist(anio, 2017, 2019), vce(cluster muni)
reg yB i.dB##i.post if inlist(anio, 2016, 2019), vce(cluster muni)

export delimited muni anio post dA dB yA yB using "F13_did.csv", replace
