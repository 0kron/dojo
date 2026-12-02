= Valuación de opciones con la FFT
== Repaso del modelo y la función característica
#v(1fr)

*Carr y Madan (1999)* @carrmadan: aplicar la FFT al precio completo de la opción, no solo a $P_1$ y $P_2$ (@hprobability).

Para una variable aleatoria $X$ con densidad $f_X$:

$ phi_X(t) = EE[e^(i t X)] = integral_RR e^(i t x) f_X(x) dif x $<char-pdf>

Por @fourier-transform y @fourier-inverse: $phi_X(-t) = cal(F)(f_X(x))$ y $f_X(x) = cal(F)^(-1)(phi_X(t))$ (paso de @hcharacteristic a @hprobability).

Con $x = ln[S_T]$ y $phi_T(u) := EE[e^(i u x)]$, por Gil-Pelaez @gilpelaez1951note se reescribe @hproposal como:

$ C = S Pi_1 - K e^(-r T) Pi_2 $

#v(1fr)
#pagebreak()

== Condición de cuadrado integrable<condicion-square-integrable>
#v(1fr)

La transformada $hat(C)(u) = integral_(-infinity)^infinity e^(-i u k) C(k) dif k$ diverge en $u = 0$:

$ lim_(k -> -infinity) C_T(k) = S_0 ==> integral_(-infinity)^infinity C(k) dif k = infinity $

*Solución de Carr y Madan* @carrmadan — factor de amortiguamiento exponencial:

$ C_T^alpha(k) = e^(alpha k) C_T(k), quad alpha > 0 $<damped-call>

Es de cuadrado integrable si y solo si:

$ EE[S_T^(alpha + 1)] < infinity $<alpha-condition>

- Elección práctica: $alpha = alpha_"max" \/ 4$ @carrmadan.

#v(1fr)
#pagebreak()

== Valuación de la opción call con Fourier
#v(1fr)

Con densidad neutral al riesgo $q_T(x)$ (@char-pdf):

$ C_T(k) = integral_k^infinity e^(-r T) (e^x - e^k) q_T(x) dif x $<c-by-q>

Transformada de Fourier del precio amortiguado @damped-call, combinada con @c-by-q (válida bajo @alpha-condition):

$ psi_T(v) = integral_(-infinity)^infinity e^(i v k) C_T^alpha(k) dif k = (e^(-r T) phi_T(v - (alpha + 1) i)) / (alpha^2 + alpha - v^2 + i(2 alpha + 1) v) $

#v(1fr)
#pagebreak()

=== Inversión y la fórmula de Carr-Madan
#v(1fr)

Invirtiendo $psi_T$ (con $psi_T(-v) = overline(psi_T(v))$) y deshaciendo @damped-call:

$ C_T(k) = e^(-alpha k) / pi integral_0^infinity Re[(e^(-i v k) e^(-r T) phi_T(v - (alpha + 1) i)) / (alpha^2 + alpha - v^2 + i(2 alpha + 1) v)] dif v $<cm-inversion>

*(En Heston, $phi_T(u)$ es $f_2$ de @hcharacteristic en $t = 0$.)*

- Una sola integral (en vez de dos en @hprobability) y sin problemas en discontinuidades (@intro-fft).
- $k$ solo aparece en $e^(-i v k)$ y $e^(-alpha k)$: el resto se reutiliza para todos los _strikes_.
- Denominador sin polos para $alpha > 0$, decaimiento $1 \/ v^2$ y finito en $v = 0$ por @alpha-condition.

#v(1fr)
#pagebreak()

=== Discretización
#v(1fr)

Mallas equiespaciadas de $N$ puntos para frecuencias y log-_strikes_:

$ v_j = eta (j - 1), quad k_u = -b + Delta k (u - 1), quad b = (N Delta k) / 2 $

Para recuperar la forma de la DFT (@dft) se impone la restricción:

$ Delta k eta = (2 pi) / N quad (==> b = pi / eta) $<fft-constraint>

*Pesos de Simpson* (para reducir el error del trapecio en @cm-inversion):

$ w_j = eta / 3 (3 + (-1)^j - bb(1)_({j = 1})) $

#v(1fr)
#pagebreak()

=== FFT de Carr-Madan
#v(1fr)

Definiendo $y_j = e^(i b v_j) psi_T(v_j) w_j$, la aproximación de @cm-inversion queda:

$ C_T(k_u) approx e^(-alpha k_u) / pi Re[sum_(j=1)^N e^(-i 2 pi (j - 1)(u - 1) \/ N) y_j] = e^(-alpha k_u) / pi Re[hat(y)_u] $<cm-fft>

*Algoritmo* ($N = 2^m$, complejidad $O(N log N)$ vía @alg-fft y @dft):
1. Fijar $alpha$ (@alpha-condition), $N = 2^m$, $eta$; calcular $Delta k = 2 pi \/ (N eta)$ y $b = pi \/ eta$.
2. Construir $v_j$ y $k_u$ (o centrar en $ln[S_0]$ con $b - ln[S_0]$).
3. Evaluar $psi_T(v_j)$ (@cm-inversion) con la función característica de Heston.
4. Formar $bold(y)$ con pesos $w_j$ y calcular $bold(hat(y))$ con la FFT (@alg-fft).
5. Recuperar $C_T(k_u) approx e^(-alpha k_u) Re[hat(y)_u] \/ pi$ para $K_u = e^(k_u)$.

#v(1fr)
#pagebreak()
