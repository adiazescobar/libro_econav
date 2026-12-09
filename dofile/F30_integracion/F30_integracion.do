* Sesion 30. Un programa, varias preguntas. Beca Talento (ficticia): se ofrece desde 60 puntos; tomarla es voluntario.
* A la mitad de los elegibles, escogida con asignacion aleatoria, se le hace una visita para explicarle la beca.
* La motivacion de cada estudiante no se observa: cambia quien toma la beca y quien se matricula.
* El efecto de la beca es mayor para puntajes bajos. Requiere rdrobust (ssc install rdrobust). Exporta F30_beca.csv.
version 18
clear all
set seed 20270827
set obs 10000
gen id = _n
gen p0 = max(0, min(100, rnormal(55, 15)))
gen puntaje = round(p0, .1)
gen elegible = puntaje >= 60
gen motivacion = rnormal()
gen estrato_alto = runiform() < .4 + .005*(p0 - 55)
gen visita = elegible & runiform() < .5
gen beca = elegible & (runiform() < invlogit(.2 + 1.5*motivacion + 1.5*visita))
* Probabilidad de matricularse sin beca y con beca (resultados potenciales)
gen tau = .30 - .006*(p0 - 60)
gen base = .10 + .005*p0 + .12*motivacion + .05*estrato_alto
gen y0 = min(1, max(0, base))
gen y1 = min(1, max(0, base + tau))
gen matricula = runiform() < cond(beca, y1, y0)
* Efecto verdadero de cada estudiante: solo existe en una simulacion
gen efecto = y1 - y0

* Bloque 1. Becados frente a no becados, sin y con controles
reg matricula beca, vce(robust)
reg matricula beca puntaje estrato_alto, vce(robust)

* Bloque 2. En el umbral: efecto de ofrecer la beca (forma reducida) y de recibirla (difusa)
rdrobust matricula puntaje, c(60)
rdrobust matricula puntaje, c(60) fuzzy(beca)

* Bloque 3. La visita, asignada aleatoriamente entre los elegibles
reg estrato_alto visita if elegible, vce(robust)
reg puntaje visita if elegible, vce(robust)
reg beca visita if elegible, vce(robust)
reg matricula visita if elegible, vce(robust)
ivregress 2sls matricula (beca = visita) if elegible, vce(robust)

* Bloque 4. Los parametros verdaderos (solo en la simulacion)
summarize efecto
summarize efecto if beca
summarize efecto if abs(p0 - 60) < 1
summarize efecto if abs(p0 - 55) < 1
* Efecto para quienes toman la beca solo si los visitan (cumplidores de la visita)
gen peso = elegible*(invlogit(.2 + 1.5*motivacion + 1.5) - invlogit(.2 + 1.5*motivacion))
summarize efecto [aweight = peso] if elegible

export delimited id puntaje estrato_alto visita beca matricula efecto using F30_beca.csv, replace
