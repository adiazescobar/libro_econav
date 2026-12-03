* F10_jardin_crear.do
* Construye la base del jardin (sesion 10): 300 madres inscritas, 150 con cupo asignado aleatoriamente.
* La base esta CONSTRUIDA, no simulada al azar: en cada grupo hay exactamente 15 madres que siempre
* usan un jardin, 60 que nunca lo usan y 75 cumplidoras, para que las cuentas den numeros redondos.
* Exporta F10_jardin.csv con id cupo usa empleo abuela (sin el tipo, que en datos reales no se ve).

clear all
set seed 20270225
* tipo: 1 siempre, 2 nunca, 3 cumplidora; cuantas por grupo y cuantas empleadas / con abuela
*   siempre: 15 por grupo, empleadas 9 (0,60 con o sin cupo), con abuela 3 (0,20)
*   nunca: 60 por grupo, empleadas 21 (0,35), con abuela 42 (0,70)
*   cumplidoras: 75 por grupo, empleadas 42 con cupo (0,56) y 33 sin cupo (0,44), con abuela 21 (0,28)
tempfile base
local fila = 0
set obs 300
gen cupo = _n <= 150
bysort cupo: gen k = _n
gen tipo = cond(k <= 15, 1, cond(k <= 75, 2, 3))
bysort cupo tipo: gen r = runiform()
bysort cupo tipo (r): gen j = _n
gen empleo = 0
replace empleo = (j <= 9)  if tipo==1
replace empleo = (j <= 21) if tipo==2
replace empleo = (j <= 42) if tipo==3 & cupo==1
replace empleo = (j <= 33) if tipo==3 & cupo==0
* abuela, asignada con otro orden aleatorio dentro de cada tipo y grupo
gen r2 = runiform()
bysort cupo tipo (r2): gen j2 = _n
gen abuela = 0
replace abuela = (j2 <= 3)  if tipo==1
replace abuela = (j2 <= 42) if tipo==2
replace abuela = (j2 <= 21) if tipo==3
* uso del jardin
gen usa = (tipo==1) | (tipo==3 & cupo==1)
* orden final al azar e identificador
gen r3 = runiform()
sort r3
gen id = _n
* comprobaciones
tab tipo cupo
table tipo cupo, statistic(mean empleo abuela)
export delimited id cupo usa empleo abuela using "F10_jardin.csv", replace
