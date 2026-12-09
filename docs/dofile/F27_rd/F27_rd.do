* Sesion 27. Regresion discontinua nitida. Caso ficticio: Beca Talento para quien saca 60 o mas en un examen de 0 a 100.
* Simula los datos, corre los bloques 1-5 y exporta F27_rd.csv para R y Python.
version 18
clear all
set seed 20270598
set obs 6000
gen id = _n
* Puntaje del examen
gen puntaje = round(max(0, min(100, rnormal(55, 15))), 0.1)
* La beca se asigna por regla: 60 o mas
gen beca = puntaje >= 60
* Matricula en educacion superior: sube suavemente con el puntaje; la beca suma 15 puntos
gen matricula = runiform() < .05 + .004*puntaje + .00012*(puntaje - 50)^2 + .15*beca
gen x = puntaje - 60
label var puntaje "Puntaje en el examen (0 a 100)"
label var beca "Recibio la Beca Talento"
label var matricula "Se matriculo en educacion superior"

* Bloque 1. La regla y el grafico
tab beca if puntaje < 60
tab beca if puntaje >= 60
preserve
gen bin = floor(puntaje/2)*2 + 1
collapse (mean) matricula (count) n = id, by(bin)
twoway (scatter matricula bin if bin < 60 & bin > 20, mcolor(navy)) (scatter matricula bin if bin >= 60 & bin < 96, mcolor(orange)), ///
	xline(60, lcolor(gs8) lpattern(dash)) xtitle("Puntaje en el examen") ytitle("Proporcion que se matricula") ///
	legend(order(1 "Sin beca" 2 "Con beca") rows(1) position(6)) note("Promedios en intervalos de 2 puntos, entre 20 y 96 (en los extremos hay muy pocos estudiantes).") ///
	graphregion(color(white)) ylabel(0(.2)1) xlabel(20(10)100)
graph export F27_rd.png, replace width(1600)
restore

* Bloque 2. Comparar con y sin beca
reg matricula beca, robust

* Bloque 3. Controlar por el puntaje en toda la muestra
reg matricula beca x, robust

* Bloque 4. Regresion lineal local: solo cerca del umbral, pendiente distinta a cada lado
reg matricula i.beca##c.x if abs(x) <= 10, robust

* Bloque 5. El ancho de la ventana
foreach h in 20 10 5 2.5 {
	quietly reg matricula i.beca##c.x if abs(x) <= `h', robust
	display "ventana " %4.1f `h' ":  efecto " %6.3f _b[1.beca] "  (EE " %5.3f _se[1.beca] ")  n = " e(N)
}
display "Efecto verdadero en el umbral = 0,15"

export delimited id puntaje beca matricula x using F27_rd.csv, replace
