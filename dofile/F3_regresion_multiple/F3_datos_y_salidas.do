* Sesion 3. Regresion multiple y sesgo por variable omitida. Base ficticia.
version 19
clear all
set seed 20270103
set obs 800
gen exper = round(10*runiform(), .1)
gen capac = round(max(0, 10 + 3*exper + rnormal(0, 6)))
gen ingreso = round(800 + 4*capac + 40*exper + rnormal(0, 150))
label var exper "Anios de experiencia laboral previa"
label var capac "Horas de capacitacion tomadas en el ultimo anio"
label var ingreso "Ingreso laboral mensual, miles de pesos"
export delimited using "F3_capacitacion.csv", replace
* Regresion larga
reg ingreso capac exper
* Regresion corta, sin experiencia
reg ingreso capac
* Regresion auxiliar: la omitida contra la incluida
reg exper capac
* Comprobacion de la formula del sesgo
quietly reg ingreso capac exper
local b1 = _b[capac]
local b2 = _b[exper]
quietly reg exper capac
local d = _b[capac]
display "largo b1 + b2*delta = " `b1' + `b2'*`d'
* Particion (Frisch-Waugh)
quietly reg capac exper
predict r_capac, resid
reg ingreso r_capac
