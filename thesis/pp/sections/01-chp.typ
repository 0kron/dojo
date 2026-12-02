= Introducción
#v(1fr)

- *Black-Scholes (1973)* @black1973pricing: referente para la _call_ europea (@bscall), pero asume volatilidad constante (@bsequation).
- *Límites empíricos*: sesgos de mercado @hestonpaper y el _Black Monday_ (1987) @enow muestran que la volatilidad fluctúa.
- *Stein y Stein (1991)* @stein1991stock: volatilidad estocástica, pero sin correlación con el precio _spot_.
- *Heston (1993)* @hestonpaper: solución en forma cerrada, varianza no negativa y _leverage effect_ @enow.

#v(1fr)
#pagebreak()

= Introducción
#v(1fr)

- En el modelo de Heston (@hmodel), las probabilidades no permiten cálculo directo $O(n)$ @carrmadan.
- *Estrategia*: obtener funciones características vía EDP e invertirlas con la transformada de Fourier.
- *FFT* (Cooley-Tukey, 1965; antecedente de Gauss, 1805) @brunton: evaluación eficiente de la DFT (@dft-intro).
- *Carr y Madan (1999)* @carrmadan: corrigen el problema de integrabilidad (@condicion-square-integrable) para aplicar la FFT (@alg-fft).

#v(1fr)
#pagebreak()

= Modelos financieros
== Modelo de Black-Scholes <bsmodel>
#v(1fr)

Movimiento browniano geométrico con volatilidad constante ($sigma = "cte"$) @shreve:

$ dif S(t) = alpha S(t) dif t + sigma S(t) dif W(t) $<bsequation>

*Opciones europeas* (_call_ y paridad _put-call_) @shreve:

$ C(S_t, t) = N(d_+) S_t - N(d_-) K e^(-r(T-t)) $<bscall>

$ P(S_t, t) = N(-d_-) K e^(-r(T-t)) - N(-d_+) S_t $<bsput>

#v(1fr)
#pagebreak()

== Modelo de Heston <hmodel>
#v(1fr)

Dinámica del activo y de la volatilidad inicial @hestonpaper:

$ dif S(t) = mu S dif t + sqrt(v(t)) S dif z_1(t) $<hvalue>

$ dif sqrt(v(t)) = -beta sqrt(v(t)) dif t + delta dif z_2(t) $<hinitvol>

Aplicando el lema de Itô ($kappa = 1/(2 beta)$, $theta = delta^2/(2 beta)$, $sigma = 2 delta$):

$ dif v(t) = kappa [theta - v(t)] dif t + sigma sqrt(v(t)) dif z_2(t) $<hvolatility>

- Correlación $rho$ entre $z_1(t)$ y $z_2(t)$.
- *Condición de Feller*: $2 kappa theta >= sigma^2 ==> v(t) > 0$ @hestonpaper.

#v(1fr)
#pagebreak()

=== Valuación de la opción _call_ europea
#v(1fr)

EDP por arbitraje estándar (con precio del riesgo de volatilidad $lambda$) @hestonpaper:

$
1/2 v S^2 (partial^2 U)/(partial S^2) + rho sigma v S (partial^2 U)/(partial S partial v) + 1/2 sigma^2 v (partial^2 U)/(partial v^2) \
+ r S (partial U)/(partial S) + {kappa [theta - v(t)] - lambda(S, v, t)}(partial U)/(partial v) - r U + (partial U)/(partial t) = 0
$<hpde>

Con condición terminal $U(S, v, T) = max(0, S - K)$ y en $v = 0$:

$ r S (partial U)/(partial S)(S, 0, t) + kappa theta (partial U)/(partial v)(S, 0, t) - r U(S, 0, t) + U_t(S, 0, t) = 0 $<hprobapde>

*Propuesta de solución* (análoga a Black-Scholes):

$ C(S, v, t) = S P_1 - K e^(-r(T-t)) P_2 $<hproposal>

#v(1fr)
#pagebreak()

=== Funciones características y probabilidades
#v(1fr)

Con $x = ln[S]$, cada probabilidad $P_j$ ($j in {1, 2}$) tiene función característica:

$ f_j(x, v, t; u) = e^(C(T - t; u) + D(T - t; u) v + i u x) $<hcharacteristic>

Inversión de Fourier para recuperar $P_j$:

$ P_j(x, v, T; ln[K]) = 1/2 + 1/pi integral_0^infinity Re[(e^(-i u ln[K]) f_j(x, v, T; u))/(i u)] dif u $<hprobability>

- Solución completa de Heston: @hproposal, @hcharacteristic y @hprobability @enow.

#v(1fr)
#pagebreak()
