* F1. Leer una regresion. Base ficticia y salidas del capitulo.
* Inscritos en un programa de empleo, linea base y seguimiento. Caso ficticio.
version 19
clear all
set seed 20270101
set obs 600
gen id = _n
gen ciudad = 1 + (runiform() > .45) + (runiform() > .7)
label define ciudad 1 "A" 2 "B" 3 "C"
label values ciudad ciudad
gen mujer  = runiform() < .55
gen hijos5 = runiform() < .30
gen meses  = 1 + floor(24*runiform())
gen edad   = 18 + floor(38*runiform())
gen p = .55 - .010*meses + .06*(ciudad==2) - .05*(ciudad==3) - .03*mujer ///
        - .02*hijos5 - .15*mujer*hijos5 + rnormal(0, .05)
gen empleo = runiform() < max(min(p, .97), .03)
gen horas  = cond(empleo, max(8, round(42 + rnormal(0, 8) - 6*mujer*hijos5)), 0)
gen ingreso = cond(empleo, round(exp(log(1100) - .015*meses + rnormal(0, .30))), .)
gen lingreso = ln(ingreso)
label var meses "Meses buscando empleo en linea base"
label var empleo "Tiene empleo a los 12 meses (0/1)"
label var horas "Horas trabajadas por semana"
label var ingreso "Ingreso laboral mensual, miles de pesos"
drop p
export delimited using "F1_inscritos.csv", replace

* 1. Pendiente con resultado continuo
reg horas meses
* 2. Resultado binario, modelo de probabilidad lineal
reg empleo meses
predict phat
sum phat
* 3. Una dummy y una categorica
reg empleo mujer
tabstat empleo, by(mujer)
reg empleo i.ciudad
tabstat empleo, by(ciudad)
* 4. Logaritmos, solo quienes trabajan
reg lingreso meses
* 5. Interaccion
reg empleo i.mujer##i.hijos5
table mujer hijos5, statistic(mean empleo) nformat(%5.3f)
* 6. Varios regresores sin interaccion
reg empleo meses mujer i.ciudad
