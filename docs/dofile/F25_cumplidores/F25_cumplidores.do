* Sesion 25. Variables instrumentales 2: cada instrumento, sus cumplidores; instrumentos debiles.
* Caso ficticio: Ruta Empleo con dos empujes, vivir cerca de una sede y un recordatorio por mensaje de texto asignado aleatoriamente.
* Simula los datos, corre los bloques 1-5 y exporta F25_cumplidores.csv y F25_piloto.csv para R y Python.
version 18
clear all
set seed 20270482
set obs 40000
gen id = _n
gen urbano = runiform() < .5
* La motivacion no se observa
gen motivado = runiform() < .5
gen cerca = runiform() < .3 + .4*urbano
* El programa asigno aleatoriamente el recordatorio a la mitad
gen sms = runiform() < .5
* La distancia frena sobre todo a los no motivados; el recordatorio mueve solo a los motivados
gen d = runiform() < .05 + .30*motivado + .05*urbano + cerca*(.40 - .25*motivado) + sms*(.40*motivado)
* El programa sirve a quien no esta motivado (20 puntos); al motivado no le cambia nada
gen empleo = runiform() < .30 + .06*urbano + .20*motivado + d*(.20 - .20*motivado)
label var cerca "Vive a menos de 2 km de una sede"
label var sms "Recibio el recordatorio"
label var d "Se inscribio en Ruta Empleo"

* Bloque 1. MCO y efecto promedio verdadero
reg empleo d urbano, robust
display "Efecto promedio verdadero = 0,10 (0,20 no motivados, 0 motivados)"

* Bloque 2. Dos primeras etapas. Solo porque simulamos, por motivacion
reg d cerca sms urbano, robust
bysort motivado: reg d cerca sms urbano, robust

* Bloque 3. VI con cada instrumento
ivregress 2sls empleo urbano (d = cerca), robust
estat firststage
ivregress 2sls empleo urbano sms (d = cerca), robust
ivregress 2sls empleo urbano cerca (d = sms), robust
estat firststage

* Bloque 4. Los dos instrumentos juntos
ivregress 2sls empleo urbano (d = cerca sms), robust
estat firststage

keep id urbano motivado cerca sms d empleo
export delimited F25_cumplidores.csv, replace

* Bloque 5. Instrumento debil: 1.000 pilotos de 200 jovenes, solo con el recordatorio
clear
set obs 200000
gen piloto = ceil(_n/200)
gen urbano = runiform() < .5
gen motivado = runiform() < .5
gen cerca = runiform() < .3 + .4*urbano
gen sms = runiform() < .5
gen d = runiform() < .05 + .30*motivado + .05*urbano + cerca*(.40 - .25*motivado) + sms*(.40*motivado)
gen empleo = runiform() < .30 + .06*urbano + .20*motivado + d*(.20 - .20*motivado)
keep piloto urbano sms d empleo
export delimited F25_piloto.csv, replace
* VI = forma reducida / primera etapa en cada piloto (igual a ivregress, mas rapido)
tempfile r
postfile P piloto b_vi f b_mco using `r'
forvalues p = 1/1000 {
	local en in `=(`p'-1)*200+1'/`=`p'*200'
	quietly reg d sms urbano `en'
	local pe = _b[sms]
	local f = (_b[sms]/_se[sms])^2
	quietly reg empleo sms urbano `en'
	local fr = _b[sms]
	quietly reg empleo d urbano `en'
	post P (`p') (`fr'/`pe') (`f') (_b[d])
}
postclose P
use `r', clear
summarize b_vi b_mco f, detail
count if f < 10
count if abs(b_vi) > .5
* Con F de 10 o mas
summarize b_vi if f >= 10, detail
* Figura: estimaciones de 1.000 pilotos, en puntos
gen vi = 100*b_vi
gen mco = 100*b_mco
twoway (histogram vi if inrange(vi,-150,150), width(5) start(-150) color(navy%60)) ///
	(histogram mco, width(5) start(-150) color(orange%60)), ///
	xline(0, lcolor(green) lwidth(medthick)) xtitle("Estimacion en cada piloto (puntos)") ytitle("Densidad") ///
	legend(order(1 "VI con el recordatorio" 2 "MCO") rows(1) position(6)) ///
	note("1.000 pilotos de 200 jovenes. Verde: efecto en los cumplidores del recordatorio (0). 12 VI fuera del eje.") ///
	graphregion(color(white)) xlabel(-150(50)150)
graph export F25_pilotos.png, replace width(1600)
count if !inrange(vi,-150,150)
