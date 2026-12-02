* Sesion 5. Errores estandar: clasico, robusto y agrupado.
* Parte 1 usa la base del curso (F1). Partes 2 y 3 simulan barrios.
* Exporta F5_barrios.csv para replicar en R o Python.
version 19
clear all

* ---- 1. Base del curso: clasico contra robusto ----
import delimited using "../F1_leer_regresion/F1_inscritos.csv", clear
* MPL: la varianza de u depende de x (sesion 2)
reg empleo meses
reg empleo meses, robust
reg horas meses
reg horas meses, robust

* ---- 2. Una muestra: 40 barrios de 25 personas ----
* y = 10 + 2 trat + v (choque del barrio, DE 2) + e (DE 4)
* Correlacion intraclase teorica: 4/(4 + 16) = 0,2
clear
set seed 20270105
set obs 40
gen barrio = _n
gen v = rnormal(0, 2)
gen r = runiform()
sort r
gen trat = _n <= 20
sort barrio
expand 25
bysort barrio: gen persona = _n
gen y = 10 + 2*trat + v + rnormal(0, 4)
* Correlacion intraclase del resultado y
loneway y barrio
reg y trat
* Correlacion intraclase de los residuos (la de y incluye la variacion del tratamiento)
predict uhat, resid
loneway uhat barrio
reg y trat, robust
reg y trat, cluster(barrio)
display "Efecto de diseno teorico 1 + 24 x 0,2 = " 1 + 24*.2 "  raiz = " sqrt(1 + 24*.2)
keep barrio persona trat y
export delimited using "F5_barrios.csv", replace

* ---- 3. 1.000 muestras: cuantas veces el IC al 95% contiene el 2 ----
capture program drop una
program define una, rclass
    syntax [, porpersona]
    drop _all
    set obs 40
    gen barrio = _n
    gen v = rnormal(0, 2)
    if "`porpersona'" == "" {
        gen r = runiform()
        sort r
        gen trat = _n <= 20
    }
    expand 25
    if "`porpersona'" != "" {
        gen r = runiform()
        sort r
        gen trat = _n <= 500
    }
    gen y = 10 + 2*trat + v + rnormal(0, 4)
    quietly reg y trat
    return scalar b = _b[trat]
    return scalar ee_cl = _se[trat]
    return scalar cubre_cl = abs(_b[trat] - 2) <= invttail(e(df_r), .025)*_se[trat]
    quietly reg y trat, robust
    return scalar ee_rob = _se[trat]
    return scalar cubre_rob = abs(_b[trat] - 2) <= invttail(e(df_r), .025)*_se[trat]
    quietly reg y trat, cluster(barrio)
    return scalar ee_agr = _se[trat]
    return scalar cubre_agr = abs(_b[trat] - 2) <= invttail(e(df_r), .025)*_se[trat]
end

* 3a. Tratamiento asignado aleatoriamente entre barrios
simulate b=r(b) ee_cl=r(ee_cl) ee_rob=r(ee_rob) ee_agr=r(ee_agr) ///
    cubre_cl=r(cubre_cl) cubre_rob=r(cubre_rob) cubre_agr=r(cubre_agr), ///
    reps(1000) seed(20270106) nodots: una
summarize b ee_cl ee_rob ee_agr cubre_cl cubre_rob cubre_agr, separator(0)

* 3b. Tratamiento asignado aleatoriamente entre personas, mismos choques de barrio
simulate b=r(b) ee_cl=r(ee_cl) ee_rob=r(ee_rob) ee_agr=r(ee_agr) ///
    cubre_cl=r(cubre_cl) cubre_rob=r(cubre_rob) cubre_agr=r(cubre_agr), ///
    reps(1000) seed(20270107) nodots: una, porpersona
summarize b ee_cl ee_rob ee_agr cubre_cl cubre_rob cubre_agr, separator(0)
