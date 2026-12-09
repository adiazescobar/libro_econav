* Laboratorio de diferencias en diferencias (sesion 18): Ruta Empleo llega en dos olas.
* Caso ficticio. Primera hora: base de ejemplo. Segunda hora: cambie "ejemplo" por su version (v01, v02...).
* No necesita paquetes externos (Stata 18 o posterior).
version 18
clear all
local v "ejemplo"

* Paso 1. Abrir la base y declarar el panel
import delimited "ruta_empleo_did_`v'.csv", clear
xtset muni anio
* entrada = 0: el municipio nunca recibe el programa
tab entrada urbano if anio == 2014

* Paso 2. Promedios por ola y año
table anio entrada, stat(mean empleo) nformat(%5.1f)
* Entre los que nunca entran: rurales (0) y urbanos (1)
table anio urbano if entrada == 0, stat(mean empleo) nformat(%5.1f)

* Paso 3. Un solo número: efectos fijos de municipio y de año
gen d = entrada > 0 & anio >= entrada
xtreg empleo d i.anio, fe vce(cluster muni)

* Paso 4. Estudio de eventos: k = años desde la entrada; referencia k = -1 (los que nunca entran van ahí)
gen k = cond(entrada > 0, anio - entrada, -1)
gen e = k + 10
* e = 9 es k = -1; e = 5 es k = -5; e = 15 es k = 5
xtreg empleo ib9.e i.anio, fe vce(cluster muni)

* Paso 5. Las comparaciones escondidas en el paso 3 (Goodman-Bacon)
xtdidregress (empleo) (d), group(muni) time(anio)
estat bdecomp

* Paso 6. Callaway-Sant'Anna contra los que nunca entran: sin y con urbano
xthdidregress ra (empleo) (d), group(muni) controlgroup(never)
estat aggregation
xthdidregress ra (empleo urbano) (d), group(muni) controlgroup(never)
estat aggregation
estat aggregation, dynamic

* Paso 7. La trampa: arreglar la tendencia urbana dentro del paso 3
xtreg empleo d i.anio i.urbano#i.anio, fe vce(cluster muni)
