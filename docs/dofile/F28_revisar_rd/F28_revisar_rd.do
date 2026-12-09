* Sesion 28. Como revisar una regresion discontinua. Beca Talento (ficticia): 60 o mas en un examen de 0 a 100.
* Dos mundos: limpio, y uno donde los colegios privados logran subir a 60 a parte de sus estudiantes con 56 a 59,8.
* Requiere rdrobust y rddensity (ssc install rdrobust; ssc install rddensity). Exporta F28_rd.csv para R y Python.
version 18
clear all
set seed 20270624
set obs 6000
gen id = _n
gen p0 = max(0, min(100, rnormal(55, 15)))
* Caracteristicas previas al examen
gen privado = runiform() < .2 + .004*(p0 - 55)
gen educ_madre = round(9 + .08*(p0 - 55) + 2*privado + rnormal(0, 3))
* Mundo limpio: el puntaje es el del examen
gen puntaje = round(p0, .1)
* Mundo manipulado: 70% de los privados con 56 a 59,8 pasan a 60-61
gen puntaje_m = puntaje
replace puntaje_m = round(60 + runiform(), .1) if privado & inrange(puntaje, 56, 59.8) & runiform() < .7
gen u = runiform()
foreach m in "" "_m" {
	gen beca`m' = puntaje`m' >= 60
	gen matricula`m' = u < .05 + .004*p0 + .00012*(p0 - 50)^2 + .15*beca`m' + .25*privado
}
label var puntaje "Puntaje (mundo limpio)"
label var puntaje_m "Puntaje (mundo manipulado)"

* Bloque 1. rdrobust en el mundo limpio: ventana escogida con un criterio y su intervalo
rdrobust matricula puntaje, c(60)
rdrobust matricula puntaje, c(60) h(10) kernel(uniform)

* Bloque 2. Cuantos estudiantes hay a cada lado: la densidad
rddensity puntaje, c(60)
rddensity puntaje_m, c(60)
twoway (histogram puntaje if inrange(puntaje,40,80), width(1) start(40) color(navy%50)) ///
	(histogram puntaje_m if inrange(puntaje_m,40,80), width(1) start(40) color(orange%50)), ///
	xline(60, lcolor(gs8) lpattern(dash)) xtitle("Puntaje") ytitle("Densidad") ///
	legend(order(1 "Mundo limpio" 2 "Mundo manipulado") rows(1) position(6)) graphregion(color(white))
graph export F28_densidad.png, replace width(1600)

* Bloque 3. Caracteristicas previas en el umbral: no deberian saltar
foreach v in privado educ_madre {
	rdrobust `v' puntaje, c(60)
	rdrobust `v' puntaje_m, c(60)
}

* Bloque 4. El efecto en el mundo manipulado
rdrobust matricula_m puntaje_m, c(60)

* Bloque 5. Umbrales falsos en el mundo limpio: no deberia haber salto en 50 ni en 70
rdrobust matricula puntaje if puntaje < 60, c(50)
rdrobust matricula puntaje if puntaje >= 60, c(70)

display "Efecto verdadero en el umbral = 0,15"
export delimited id puntaje puntaje_m privado educ_madre matricula matricula_m using F28_rd.csv, replace
