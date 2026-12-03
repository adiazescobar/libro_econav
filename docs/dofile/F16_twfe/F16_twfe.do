* Sesion 16. Diferencias en diferencias con muchos anios: estudio de eventos y entradas en momentos distintos.
* Caso ficticio: Ruta Empleo llega a 50 municipios en 2016 y a otros 50 en 2019; 100 municipios nunca lo reciben.
* Resultado: tasa de empleo formal juvenil del municipio (%), 2014-2021. Tendencias paralelas se cumplen por construccion.
* Escenario C: el efecto es 3 puntos desde el primer anio, siempre.
* Escenario D: el efecto crece con el tiempo en el programa: 1 punto el primer anio y 1,5 mas cada anio.
* Correr desde esta carpeta: exporta F16_twfe.csv y dos figuras.
version 19
clear all
set seed 20270318
set obs 200
gen muni = _n
gen a = rnormal(0, 3)                       // lo propio de cada municipio, fijo en el tiempo
gen cohorte = 0                             // anio de entrada; 0 = nunca entra
replace cohorte = 2016 if _n <= 50
replace cohorte = 2019 if _n > 50 & _n <= 100
replace a = a + 6 if cohorte == 2016        // los primeros en entrar tenian mas empleo
replace a = a + 3 if cohorte == 2019
expand 8
bysort muni: gen anio = 2013 + _n
gen choque = rnormal(0, 1.5)
gen d = cohorte > 0 & anio >= cohorte       // 1 = ese anio el municipio ya tiene el programa
gen k = anio - cohorte if cohorte > 0       // anios desde la entrada (negativo = antes)
gen y0 = 30 + a + 0.8*(anio - 2014) + choque
gen efC = 3*d
gen efD = cond(d, 1 + 1.5*k, 0)
gen yC = y0 + efC
gen yD = y0 + efD
xtset muni anio

* ---------------------------------------------------------------
* Bloque 1. Quien entra cuando: medias por grupo y anio (escenario D)
* ---------------------------------------------------------------
tab cohorte if anio == 2014
preserve
collapse (mean) yD, by(cohorte anio)
reshape wide yD, i(anio) j(cohorte)
list, noobs sep(0)
twoway (connected yD2016 anio) (connected yD2019 anio) (connected yD0 anio), ///
    xline(2015.5 2018.5, lpattern(dash)) xlabel(2014(1)2021) ///
    legend(order(1 "Entran en 2016" 2 "Entran en 2019" 3 "Nunca entran") rows(1) position(6)) ///
    ytitle("Empleo formal juvenil (%)") xtitle("") graphregion(margin(medium)) name(g1, replace)
graph export F16_grupos.png, replace width(1400)
restore

* ---------------------------------------------------------------
* Bloque 2. Efecto constante (escenario C): la regresion con efectos fijos acierta
* ---------------------------------------------------------------
xtreg yC d i.anio, fe vce(cluster muni)

* ---------------------------------------------------------------
* Bloque 3. Estudio de eventos (escenario D): un coeficiente por anio desde la entrada
* Referencia: el anio antes de entrar (k = -1). Los que nunca entran tambien van en la referencia.
* ---------------------------------------------------------------
gen e = k + 10 if cohorte > 0               // k = -5...5 se vuelve 5...15
replace e = 9 if cohorte == 0               // 9 es k = -1
xtreg yD ib9.e i.anio, fe vce(cluster muni)
matrix B = r(table)
preserve
clear
set obs 11
gen k = _n - 6
gen b = .
gen li = .
gen ls = .
forvalues j = 1/11 {
    local cat = `j' + 4
    if `cat' != 9 {
        quietly replace b  = B[1, colnumb(B, "`cat'.e")] in `j'
        quietly replace li = B[5, colnumb(B, "`cat'.e")] in `j'
        quietly replace ls = B[6, colnumb(B, "`cat'.e")] in `j'
    }
    else quietly replace b = 0 in `j'
}
gen verdadero = cond(k >= 0, 1 + 1.5*k, 0)
list, noobs sep(0)
twoway (rcap li ls k) (scatter b k) (line verdadero k, lpattern(dash)), ///
    xline(-0.5, lpattern(dot)) yline(0) xlabel(-5(1)5) ///
    legend(order(2 "Estimado" 1 "IC 95%" 3 "Efecto verdadero") rows(1) position(6)) ///
    xtitle("Años desde la entrada al programa") ytitle("Puntos de empleo") ///
    graphregion(margin(medium)) name(g2, replace)
graph export F16_eventos.png, replace width(1400)
restore

* ---------------------------------------------------------------
* Bloque 4. Un solo numero (escenario D): la regresion con efectos fijos se equivoca
* ---------------------------------------------------------------
xtreg yD d i.anio, fe vce(cluster muni)
summarize efD if d                          // el efecto promedio verdadero en los tratados

* ---------------------------------------------------------------
* Bloque 5. Por que: la regresion promedia cuatro comparaciones 2x2
* ---------------------------------------------------------------
xtdidregress (yD) (d), group(muni) time(anio) vce(cluster muni)
estat bdecomp
* La misma cuenta a mano para la comparacion problematica: entran en 2019 frente a los de 2016,
* entre 2016-2018 (antes) y 2019-2021 (despues). Los de 2016 ya tienen el programa y su efecto sigue creciendo.
quietly summarize yD if cohorte == 2019 & inrange(anio, 2019, 2021)
scalar t1 = r(mean)
quietly summarize yD if cohorte == 2019 & inrange(anio, 2016, 2018)
scalar t0 = r(mean)
quietly summarize yD if cohorte == 2016 & inrange(anio, 2019, 2021)
scalar c1 = r(mean)
quietly summarize yD if cohorte == 2016 & inrange(anio, 2016, 2018)
scalar c0 = r(mean)
display "2019 frente a 2016 (los de 2016 como control): " %6.2f (t1 - t0) - (c1 - c0)

* ---------------------------------------------------------------
* Bloque 6. La alternativa: comparar cada grupo solo con los que nunca entran (Callaway y Sant'Anna)
* ---------------------------------------------------------------
xthdidregress ra (yD) (d), group(muni) controlgroup(never) vce(cluster muni)
estat aggregation                           // un numero: promedio sobre municipios-anio tratados
estat aggregation, dynamic                  // por anios desde la entrada

export delimited muni anio cohorte d k yC yD using "F16_twfe.csv", replace
