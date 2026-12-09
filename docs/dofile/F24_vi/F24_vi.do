* Sesion 24. Variables instrumentales. Caso ficticio: vivir cerca de una sede de Ruta Empleo como instrumento.
* Simula los datos, corre los bloques 1-6 y exporta F24_vi.csv para R y Python.
version 18
clear all
set seed 20270429
set obs 5000
gen id = _n
gen urbano = runiform() < .5
* La motivacion no se observa
gen motivado = runiform() < .5
* Las sedes estan sobre todo en zonas urbanas
gen cerca = runiform() < .3 + .4*urbano
* Inscribirse: mas si vive cerca y si esta motivado
gen d = runiform() < .15 + .35*cerca + .25*motivado + .05*urbano
* Empleo: el programa lo sube 10 puntos; lo urbano y la motivacion tambien
gen empleo = runiform() < .30 + .06*urbano + .20*motivado + .10*d
label var cerca "Vive a menos de 2 km de una sede"
label var d "Se inscribio en Ruta Empleo"

* Bloque 1. MCO. Solo porque simulamos podemos ver la motivacion
tabstat motivado, by(d)
reg empleo d, robust
reg empleo d urbano, robust

* Bloque 2. Primera etapa: vivir cerca sube la inscripcion
reg d cerca urbano, robust
test cerca

* Bloque 3. Forma reducida: vivir cerca y el empleo
reg empleo cerca urbano, robust

* Bloque 4. VI: forma reducida / primera etapa, y con ivregress
quietly reg empleo cerca urbano
scalar fr = _b[cerca]
quietly reg d cerca urbano
scalar pe = _b[cerca]
display "forma reducida / primera etapa = " %6.4f fr/pe
ivregress 2sls empleo urbano (d = cerca), robust
estat firststage

* Bloque 5. Sin controlar por lo urbano: falla la independencia del instrumento
tab urbano cerca, row
ivregress 2sls empleo (d = cerca), robust

* Bloque 6. Dos etapas a mano: mismo coeficiente, error estandar equivocado
quietly reg d cerca urbano
predict dhat
reg empleo dhat urbano, robust
display "Efecto verdadero = 0,10 para todos"

keep id urbano cerca d empleo motivado
export delimited F24_vi.csv, replace
