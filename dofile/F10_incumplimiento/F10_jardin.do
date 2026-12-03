* F10_jardin.do
* Sesion 10: el jardin con incumplimiento. Lee F10_jardin.csv (300 madres).
* cupo = 1 si se le asigno aleatoriamente un cupo; usa = 1 si usa un jardin; empleo = 1 si trabaja a los seis meses;
* abuela = 1 si vive con una abuela que puede cuidar al nino (medida antes de la asignacion).

import delimited "F10_jardin.csv", clear

* 1. Comparacion por uso (as-treated): no es un efecto causal
reg empleo usa, vce(robust)

* 2. El ITT: efecto de asignar el cupo
reg empleo cupo, vce(robust)
scalar itt = _b[cupo]

* 3. La primera etapa: cuanto aumenta el uso al asignar el cupo
reg usa cupo, vce(robust)
scalar fe = _b[cupo]

* 4. El cociente de Wald: el LATE, el efecto en las cumplidoras
display "LATE = ITT / primera etapa = " %6.3f itt/fe

* 5. Cuantas son de cada tipo
summarize usa if cupo==0
scalar pi_s = r(mean)
summarize usa if cupo==1
scalar pi_n = 1 - r(mean)
display "Siempre: " %5.2f pi_s "   Nunca: " %5.2f pi_n "   Cumplidoras: " %5.2f 1-pi_s-pi_n

* 6. Como son las cumplidoras: proporcion que vive con abuela
*    siempre: las que usan sin cupo; nunca: las que no usan con cupo; cumplidoras: con la formula
summarize abuela if cupo==0 & usa==1
summarize abuela if cupo==1 & usa==0
gen abuela_usa = abuela*usa
summarize abuela_usa if cupo==1
scalar a1 = r(mean)
summarize abuela_usa if cupo==0
display "Cumplidoras que viven con abuela: " %5.2f (a1 - r(mean))/fe

* 7. Tabla de promedios por cupo y uso (para la version a mano)
table cupo usa, statistic(frequency) statistic(mean empleo abuela)
