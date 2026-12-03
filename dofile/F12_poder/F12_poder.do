* Sesion 12. Poder estadistico: cuantas personas hacen falta.
* Sala de computo. Primero se simula el experimento muchas veces; despues se usa el comando power.
* Ejemplo: oferta asignada aleatoriamente; resultado: empleo (1 = trabaja). Sin oferta trabaja 55%.
* Correr desde esta carpeta.
version 19
clear all
set seed 20270304

* ---------------------------------------------------------------
* Bloque 1. El poder es una frecuencia: repetir el experimento 2.000 veces
* 1.000 personas por grupo, empleo 55% sin oferta y 60% con oferta (efecto verdadero: 5 puntos)
* ---------------------------------------------------------------
program define un_experimento, rclass
    syntax , n(integer) p0(real) p1(real)
    clear
    set obs `=2*`n''
    gen z = _n > `n'
    gen y = runiform() < cond(z, `p1', `p0')
    quietly reg y z, vce(robust)
    return scalar b = _b[z]
    return scalar rechaza = abs(_b[z]/_se[z]) > invnormal(.975)
end
simulate b = r(b) rechaza = r(rechaza), reps(2000) nodots: un_experimento, n(1000) p0(.55) p1(.60)
summarize b rechaza
* Poder simulado: proporcion de experimentos que rechazan. Comparar con la formula:
power twoproportions .55 .60, n1(1000) n2(1000)
* Entre los experimentos que rechazan, el efecto estimado promedio es mayor que 0,05
summarize b if rechaza == 1

* ---------------------------------------------------------------
* Bloque 2. Cuantas personas para 80% de poder
* ---------------------------------------------------------------
power twoproportions .55 .60, power(.8)

* ---------------------------------------------------------------
* Bloque 3. El efecto minimo detectable con la muestra disponible (2.000 personas)
* ---------------------------------------------------------------
power twoproportions .55, n(2000) power(.8)

* ---------------------------------------------------------------
* Bloque 4. Lo que pide la implementacion
* (a) Incumplimiento: solo la mitad usa la oferta, y nadie sin oferta. El efecto de la oferta cae a 2,5 puntos
power twoproportions .55 .575, power(.8)
* (b) Atricion: si se pierde a 20%, hay que reclutar N/0,8
quietly power twoproportions .55 .60, power(.8)
display "Reclutar: " ceil(r(N)/.8) "  para quedar con " r(N)
* (c) Grupos: se asignan barrios de 20 personas, correlacion intra-grupo 0,05
power twoproportions .55 .60, power(.8) cluster m1(20) m2(20) rho(.05)
