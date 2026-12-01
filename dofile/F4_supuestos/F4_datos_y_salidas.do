* Sesion 4. Supuestos de MCO: error de medicion en x y en y.
* Datos simulados: 2.000 personas. Verdadero beta1 = 3, Var(x) = 4, Var(e) = 1.
* Exporta F4_medicion.csv para replicar en R o Python.
version 19
clear all
set seed 20270104
set obs 2000
gen x  = rnormal(10, 2)
gen y  = 5 + 3*x + rnormal(0, 4)
gen x_medida = x + rnormal(0, 1)
gen y_medida = y + rnormal(0, 4)
sum x x_medida

* 1. x verdadero
reg y x
* 2. x medido con error: atenuacion
reg y x_medida
* 3. y medido con error: insesgado, menos preciso
reg y_medida x

display "Factor teorico Var(x)/(Var(x)+Var(e)) = " 4/(4+1)
display "Prediccion: 3 x 0,8 = " 3*4/(4+1)

* Residuos y errores: los residuos de la regresion 2 no se correlacionan con x_medida
quietly reg y x_medida
predict uhat, resid
gen u_nuevo = y - 5 - 3*x_medida
correlate uhat x_medida
correlate u_nuevo x_medida

keep x y x_medida y_medida
export delimited using "F4_medicion.csv", replace
