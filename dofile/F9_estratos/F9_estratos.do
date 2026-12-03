* Sesion 9. Estratos con probabilidades distintas (como Jovenes en Accion).
* 20 instituciones; cada una asigna aleatoriamente la oferta con su propia probabilidad p.
* Resultado: empleo (0/1). Se comparan tres estimadores con el ATE verdadero.
clear all
set more off
set seed 20270223

* ---- 1. Las instituciones ----
set obs 20
gen inst = _n
gen p = round(0.97 - 0.37*((inst - 1)/19)^1.8, 0.01)   // media 0,84, de 0,12 (articulo: 0,85 y 0,12)
gen n = runiformint(200, 400)                           // inscritos por institucion
gen mu0 = 0.55 + 0.9*(p - 0.85)                         // empleo sin oferta: mayor donde p es alta
gen tau = 0.05 + 0.35*(0.85 - p)                        // efecto: mayor donde p es baja
summarize p, detail

* Pesos teoricos: tamano q, y efectos fijos q*p*(1-p)
egen N = total(n)
gen q = n / N
gen qpp = q*p*(1 - p)
egen sqpp = total(qpp)
gen lambda = qpp / sqpp
egen ATE = total(q*tau)
egen FE_teo = total(lambda*tau)
list inst p n mu0 tau q lambda, noobs sep(0)
display "ATE = " ATE[1] "   efectos fijos (teorico) = " FE_teo[1]
save F9_instituciones, replace

* ---- 2. Una muestra ----
expand n
gen u = runiform()
gen D = runiform() < p
gen y0 = u < mu0
gen y1 = u < mu0 + tau
gen y = cond(D, y1, y0)
export delimited inst D y using "F9_muestra.csv", replace

* (a) Diferencia de promedios sin instituciones
reg y D, vce(robust)
* (b) Efectos fijos de institucion
reg y D i.inst, vce(robust)
* (c) Diferencia dentro de cada institucion, promediada con el tamano de cada una (ATE).
*     Una institucion sin tratados o sin controles no tiene con que comparar: se deja por fuera.
bysort inst: egen ambos = sd(D)
reg y i.D##i.inst if ambos > 0, vce(robust)
margins, dydx(D)

* ---- 3. Monte Carlo: 500 muestras ----
program define unamuestra, rclass
  use F9_instituciones, clear
  expand n
  gen u = runiform()
  gen D = runiform() < p
  gen y = cond(D, u < mu0 + tau, u < mu0)
  reg y D
  return scalar junta = _b[D]
  reg y D i.inst
  return scalar fe = _b[D]
  bysort inst: egen ambos = sd(D)
  reg y i.D##i.inst if ambos > 0
  margins, dydx(D)
  return scalar ate = r(table)[1, 2]
end
simulate junta = r(junta) fe = r(fe) ate = r(ate), reps(500) nodots: unamuestra
summarize
