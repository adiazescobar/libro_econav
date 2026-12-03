* Sesion 17. Cuando tendencias paralelas no es creible: firmar el sesgo, covariables y triple diferencias.
* Caso ficticio: en 2018 Ruta Empleo llega a 60 de 200 municipios; la gobernacion prefirio los urbanos.
* En los municipios urbanos el empleo crece mas rapido (1 punto mas por anio), con o sin programa.
* Resultado: tasa de empleo formal (%) de jovenes (18-28, elegibles) y de adultos (29-45, no elegibles), 2014-2020.
* Escenario A (yA): efecto 3 en jovenes de municipios con programa desde 2018.
* Escenario B (yB): ademas, en 2018 la gobernacion abre oficinas de empleo en los mismos municipios: +2 para todas las edades.
* Correr desde esta carpeta: exporta F17_did3.csv y dos figuras.
version 18
clear all
set seed 20270338
set obs 200
gen muni = _n
gen urbano = _n <= 80                         // 80 municipios urbanos, 120 rurales
gen d = (urbano & _n <= 45) | (!urbano & _n <= 95)   // 45 urbanos y 15 rurales reciben el programa
gen a = rnormal(0, 3)
expand 7
bysort muni: gen anio = 2013 + _n
expand 2
bysort muni anio: gen joven = _n == 1
gen post = anio >= 2018
gen choque = rnormal(0, 0.7)
gen y0 = 30 + a + 5*(1 - joven) + 0.8*(anio - 2014) + 1.0*urbano*(anio - 2014) + choque
gen yA = y0 + 3*d*post*joven
gen yB = yA + 2*d*post
gen k = anio - 2018
xtset, clear
egen celda = group(muni joven)

* ---------------------------------------------------------------
* Bloque 1. DiD de jovenes, 2017 y 2019, y quien recibio el programa
* ---------------------------------------------------------------
tab urbano d if anio == 2014 & joven
reg yA i.d##i.post if joven & inlist(anio, 2017, 2019), vce(cluster muni)
scalar did = _b[1.d#1.post]

* ---------------------------------------------------------------
* Bloque 2. Estudio de eventos de jovenes: los anios previos delatan una tendencia distinta
* ---------------------------------------------------------------
gen e = cond(d, k + 10, 9)                    // 9 es k = -1; los sin programa van en la referencia
xtreg yA ib9.e i.anio if joven, fe i(muni) vce(cluster muni)
matrix B = r(table)
preserve
clear
set obs 7
gen k = _n - 5
gen b = .
gen li = .
gen ls = .
forvalues j = 1/7 {
    local cat = `j' + 5
    if `cat' != 9 {
        quietly replace b  = B[1, colnumb(B, "`cat'.e")] in `j'
        quietly replace li = B[5, colnumb(B, "`cat'.e")] in `j'
        quietly replace ls = B[6, colnumb(B, "`cat'.e")] in `j'
    }
    else quietly replace b = 0 in `j'
}
list, noobs sep(0)
* Pendiente de los coeficientes previos (k = -4 a -1): la diferencia de tendencias por anio
reg b k if k < 0
scalar pend = _b[k]
twoway (rcap li ls k) (scatter b k) (lfit b k if k < 0, range(-4 2) lpattern(dash)), ///
    xline(-0.5, lpattern(dot)) yline(0) xlabel(-4(1)2) ///
    legend(order(2 "Estimado" 1 "IC 95%" 3 "Si la tendencia de antes siguiera") rows(1) position(6)) ///
    xtitle("Años desde la llegada del programa (2018 = 0)") ytitle("Puntos de empleo") ///
    graphregion(margin(medium)) name(g1, replace)
graph export F17_eventos.png, replace width(1400)
restore

* ---------------------------------------------------------------
* Bloque 3. Firmar y acotar el sesgo: si la diferencia de tendencias de antes siguiera
* ---------------------------------------------------------------
* Entre 2017 y 2019 hay dos anios: si la diferencia de tendencias de antes siguiera, el sesgo seria 2 x pendiente.
display "DiD 2017-2019: " %5.2f did "; pendiente previa: " %5.2f pend " por anio"
display "Sesgo si la tendencia sigue igual: " %5.2f 2*pend "; DiD menos ese sesgo: " %5.2f did - 2*pend
display "Para que el efecto fuera cero, la diferencia de tendencias tendria que ser " %5.2f did/2 " por anio: " %4.1f did/2/pend " veces la de antes"

* ---------------------------------------------------------------
* Bloque 4. Tendencias paralelas dentro de urbanos y dentro de rurales
* ---------------------------------------------------------------
preserve
keep if joven
collapse (mean) yA, by(urbano d anio)
reshape wide yA, i(urbano anio) j(d)
gen brecha = yA1 - yA0
list, noobs sepby(urbano)
restore
reg yA i.d##i.post if joven & urbano & inlist(anio, 2017, 2019), vce(cluster muni)
reg yA i.d##i.post if joven & !urbano & inlist(anio, 2017, 2019), vce(cluster muni)
* En una sola regresion: un efecto de anio distinto para urbanos y rurales
reg yA i.d##i.post i.urbano##i.post if joven & inlist(anio, 2017, 2019), vce(cluster muni)
* El estudio de eventos con un efecto de anio distinto para urbanos y rurales: los anios previos se aplanan
xtreg yA ib9.e i.anio##i.urbano if joven, fe i(muni) vce(cluster muni)

* ---------------------------------------------------------------
* Bloque 5. Escenario B: las oficinas de empleo llegan a la vez
* ---------------------------------------------------------------
reg yB i.d##i.post if joven & inlist(anio, 2017, 2019), vce(cluster muni)
reg yB i.d##i.post if !joven & inlist(anio, 2017, 2019), vce(cluster muni)

* ---------------------------------------------------------------
* Bloque 6. Triple diferencias: jovenes menos adultos
* ---------------------------------------------------------------
reg yB i.d##i.post##i.joven if inlist(anio, 2017, 2019), vce(cluster muni)

preserve
collapse (mean) yA yB, by(d joven anio)
reshape wide yA yB, i(joven anio) j(d)
twoway (connected yB1 anio if joven, lcolor(navy) mcolor(navy)) (connected yB0 anio if joven, lcolor(cranberry) mcolor(cranberry)) ///
    (connected yB1 anio if !joven, lcolor(navy) mcolor(navy) lpattern(dash) msymbol(Oh)) (connected yB0 anio if !joven, lcolor(cranberry) mcolor(cranberry) lpattern(dash) msymbol(Oh)), ///
    xline(2017.5, lpattern(dash)) xlabel(2014(1)2020) ///
    legend(order(1 "Jóvenes, con programa" 2 "Jóvenes, sin programa" 3 "Adultos, con programa" 4 "Adultos, sin programa") rows(2) position(6)) ///
    ytitle("Empleo formal (%)") xtitle("") graphregion(margin(medium)) name(g2, replace)
graph export F17_edades.png, replace width(1400)
restore

export delimited muni anio urbano d joven post k yA yB using "F17_did3.csv", replace
