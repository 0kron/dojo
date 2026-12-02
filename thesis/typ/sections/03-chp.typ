= Valuación de opciones con la FFT
#linebreak()
Ya con el entendimiento del modelo de Heston y del funcionamiento de la transformada rápida de Fourier, podemos empezar recordando cómo se usa la versión analítica al momento de deducir las funciones explícitas para las probabilidades $P_1, P_2$ en el modelo de Heston (ver la ecuación @hprobability).
 
En 1999, Carr y Madan publicaron un artículo titulado _Option Valuation Using the Fast Fourier Transform_ @carrmadan, en el cual, a partir de la función característica de la variable aleatoria que modela el activo, encuentran una manera eficiente de aplicar una transformada de Fourier general a la valuación completa de la opción y no solo de sus elementos.


== Repaso del modelo y la función característica

Partamos de lo siguiente: toda variable aleatoria $X$ tiene asociada una función, llamada *función característica* $phi_X:RR -> CC$, tal que

$ phi_X (t) = EE[e^(i t X)] $

Es claro que, si $X$ tiene una función generadora de momentos, entonces 

$ phi_X (-i t) = EE[e^(i(-i t) X)] = EE[e^(t X)] = M_X (t) $

Más aún, por el teorema del estadístico inconsciente, tenemos

$ EE[e^(i t X)] = integral_RR e^(i t x) f_X (x) dif x = phi_X (t) $<char-pdf>
Esto implica, por la definición de la transformada de Fourier (@fourier-transform y @fourier-inverse), que 
$ phi_X (-t) = cal(F)(f_X (x)), quad f_X(x) = cal(F)^(-1) (phi_X (t)) $

Con esto tenemos suficiente herramienta para entender el paso de @hcharacteristic a @hprobability; es decir, se aplicó la inversa de Fourier y se tomó la parte real.

Para el análisis pertinente a la valuación de la opción _call_ europea, tomamos nuevamente la función característica del log-precio, es decir, $x = ln[S_T]$, con lo que podemos empezar con la función característica 
$ phi_T (u) := EE[e^(i u x)] $

Y aplicando la fórmula de Gil-Pelaez @gilpelaez1951note, obtenemos las siguientes fórmulas para $P_(1, 2)$ de @hproposal:

$ 
Pi_2 = P_2 = Pr[z >= ln[K]] &= 1/2 + 1/pi integral_0^infinity Re[(e^(-i u k) phi_T (u))/(i u)] dif u \ 
Pi_1 &= 1/2 + 1/pi integral_0^infinity Re[(e^(-i u k) phi_T (u - i))/(i u phi_T (-i))] dif u
$

#linebreak()

Con lo que Carr y Madan reescriben @hproposal como 
$ C = S Pi_1 - K e^(-r T) Pi_2 $

== Condición de cuadrado integrable<condicion-square-integrable>

Como vimos en la deducción de la transformada de Fourier, tenemos como requisito para toda función a la que le apliquemos $cal(F)$ que esta sea de cuadrado integrable, es decir, que $||f||_2 < infinity$. Observemos que, si pudiéramos obtener la transformada de Fourier del precio de la _call_ con respecto al parámetro del precio de ejercicio, tendríamos

$ hat(C)(u) = integral_(-infinity)^infinity e^(-i u k) C(k) dif k $

Y en $u = 0$, 

$ hat(C)(0) = integral_(-infinity)^infinity C(k) dif k $

Cuando $k -> -infinity$, dado que $k = ln[K]$, esto implica que $K -> 0$ y que, a su vez, como $C = max(0, S_T - K)$, entonces $C(k) -> S_T$. Ahora, 

$ lim_(K -> 0^+) C_T (k) = e^(-r T) EE[S_T] = EE[e^(-r T) S_T] = S_0 $

Esto se debe a que la esperanza está bajo la distribución de probabilidad neutral al riesgo y, por lo tanto, el precio descontado es una martingala, de donde sale la última igualdad. Así, existe un $R>0$ tal que, con $k < -R$, se cumple que $C(k) >= S_0 / 2$, y por lo tanto

$ integral_(-infinity)^infinity C(k) dif k >= integral_(-infinity)^(-R) S_0/2 dif k = infinity $

Es decir, $hat(C)(0)$ diverge y, por lo tanto, la norma $||C||_2$ no está acotada, por lo que no podemos obtener la transformada de Fourier de la _call_. Carr y Madan @carrmadan resuelven este obstáculo introduciendo un _factor de amortiguamiento_ exponencial. Se define el precio modificado de la _call_ como

$ C_T^alpha (k) = e^(alpha k) C_T(k), quad alpha > 0. $<damped-call>

Para un rango adecuado de valores positivos de $alpha$, la función $C_T^alpha (k)$ decae exponencialmente tanto en $k -> -infinity$ como en $k -> +infinity$, y por tanto es de cuadrado integrable. La condición precisa es que el momento de orden $alpha + 1$ del activo subyacente sea finito:

$ EE[S_T^(alpha + 1)] < infinity. $<alpha-condition>

En el modelo de Heston, esta condición se traduce en una restricción sobre la volatilidad de la varianza y los parámetros de reversión a la media. Se aclara que debe encontrarse la cota superior $alpha_"max"$ de los valores de $alpha$ para los que se cumple @alpha-condition y, con esta, una buena elección para $alpha$ es un cuarto de esta cota superior, $alpha = alpha_"max" \/ 4$ @carrmadan.

== Valuación de la opción call con Fourier

Tengamos un preámbulo. Dada la propiedad descrita en @char-pdf, la equivalencia entre la densidad de probabilidad y la función característica de la misma variable aleatoria, si bajo el log-precio tenemos la densidad de probabilidad neutral al riesgo $q_T (x)$, entonces 

$ phi_T (u) = integral_(-infinity)^infinity e^(i u x) q_T (x) dif x $

Mientras que también tenemos
$ C_T (k) = integral_k^infinity e^(-r T) (e^x - e^k) q_T (x) dif x $<c-by-q>

Con el factor de amortiguamiento $e^(alpha k)$ introducido en @damped-call, la función $C_T^alpha (k)$ sí admite transformada de Fourier, por lo que la tomamos como

$ psi_T (v) = integral_(-infinity)^infinity e^(i v k) C_T^alpha(k) dif k $

Y juntando con lo que ya teníamos en la ecuación @c-by-q, obtenemos

$ psi_T (v) &= integral_(-infinity)^infinity e^(i v k) integral_k^infinity e^(alpha k) e^(-r T) (e^x - e^k) q_T (x) dif x dif k \ 
  &= (e^(-r T) phi_T (v-(alpha + 1) i)) / (alpha^2 + alpha - v^2 + i(2 alpha + 1) v)
$


Donde el segundo paso resulta de intercambiar el orden de integración e integrar primero respecto de $k$, lo cual es válido cuando se cumple @alpha-condition.

=== Inversión y la fórmula de Carr-Madan

Como $psi_T$ es la transformada de Fourier de $C_T^alpha$, con la misma convención $e^(i v k)$ de @char-pdf, aplicamos la inversa y deshacemos el amortiguamiento de @damped-call:

$ C_T (k) = e^(-alpha k) / (2 pi) integral_(-infinity)^infinity e^(-i v k) psi_T (v) dif v $

Como $C_T^alpha$ es real, se cumple $psi_T (-v) = overline(psi_T (v))$, de modo que la parte real del integrando es par y la imaginaria es impar. Por lo tanto, la mitad negativa de la integral duplica a la positiva y llegamos a la *fórmula de Carr-Madan*

$ C_T (k) = e^(-alpha k) / pi integral_0^infinity Re[e^(-i v k) psi_T (v)] dif v = e^(-alpha k) / pi integral_0^infinity Re[(e^(-i v k) e^(-r T) phi_T (v - (alpha + 1) i)) / (alpha^2 + alpha - v^2 + i(2 alpha + 1) v)] dif v $<cm-inversion>

En el modelo de Heston, $phi_T (u)$ es la función característica $f_2$ de @hcharacteristic evaluada en $t = 0$, es decir, con $T - t = T$.

Esto cambia el panorama respecto a @hprobability en varios sentidos. El precio de la opción queda en una sola integral y no en dos, una por cada probabilidad $P_1, P_2$, y se trabaja con el precio completo y no con su descomposición, que era la fuente de las complicaciones numéricas mencionadas en @intro-fft. Además, el precio de ejercicio solo aparece en $e^(-i v k)$ y en $e^(-alpha k)$, por lo que el resto del integrando no depende de $k$ y se reutiliza para todos los precios de ejercicio. Por último, el denominador es $(alpha + i v)(alpha + 1 + i v)$, que no se anula si $alpha > 0$ y hace que el integrando decaiga como $1 \/ v^2$. En $v = 0$ el integrando es finito justamente porque $phi_T (-(alpha + 1) i) = EE[S_T^(alpha + 1)] < infinity$, es decir, por @alpha-condition.

=== Discretización

Para evaluar @cm-inversion numéricamente, discretizamos la integral con una malla de $N$ puntos equiespaciados con paso $eta$

$ v_j = eta (j - 1), quad j = 1, dots, N $

y la aproximamos por una suma. Con la regla del trapecio,

$ C_T (k) approx e^(-alpha k) / pi sum_(j=1)^N Re[e^(-i v_j k) psi_T (v_j)] eta $

Ahora, para aprovechar la FFT necesitamos evaluar el precio en una malla de $N$ log-precios de ejercicio igualmente espaciados con paso $Delta k$ y centrados en $0$

$ k_u = -b + Delta k (u - 1), quad u = 1, dots, N, quad b = (N Delta k) / 2 $

Con esto, $e^(-i v_j k_u) = e^(i b v_j) e^(-i Delta k eta (j - 1)(u - 1))$, y para que el segundo factor tenga la forma de la DFT de @dft pedimos

$ Delta k eta = (2 pi) / N $<fft-constraint>

De @fft-constraint se sigue que $b = pi \/ eta$. Esta restricción implica un compromiso: un paso $eta$ pequeño mejora la integración numérica, pero aumenta $Delta k$ y por lo tanto se separan más los precios de ejercicio; para tener ambos finos hay que aumentar $N$.

El error del trapecio puede reducirse con la regla de Simpson, cuyos pesos para $j = 1, dots, N$ son

$ w_j = eta / 3 (3 + (-1)^j - bb(1)_({j = 1})) $

es decir, $eta \/ 3$ por $[1, 4, 2, 4, 2, dots]$. El extremo $v_N$ no recibe peso $1$, pero el integrando ya es prácticamente nulo ahí.

=== FFT de Carr-Madan

Definimos el vector $bold(y) = [y_1, dots, y_N]$ con

$ y_j = e^(i b v_j) psi_T (v_j) w_j $

Con lo que la aproximación de @cm-inversion queda

$ C_T (k_u) approx e^(-alpha k_u) / pi Re[sum_(j=1)^N e^(-i 2 pi (j-1)(u-1) \/ N) y_j] = e^(-alpha k_u) / pi Re[hat(y)_u] $<cm-fft>

donde $bold(hat(y)) = F_N bold(y)$ es la DFT de $bold(y)$ de @dft. Si $N = 2^m$, la FFT de @alg-fft calcula $bold(hat(y))$ en $O(N log N)$ operaciones, y con ello los $N$ precios $C_T (k_u)$, con precios de ejercicio $K_u = e^(k_u)$, de una sola vez, en lugar de las $O(N^2)$ operaciones de evaluar la suma directamente.

Resumiendo, el algoritmo es el siguiente:

1. Fijar $alpha$ (según @alpha-condition), $N = 2^m$ y $eta$, y calcular $Delta k = 2 pi \/ (N eta)$ y $b = pi \/ eta$.
2. Construir las mallas $v_j = eta (j - 1)$ y $k_u = -b + Delta k (u - 1)$.
3. Evaluar $psi_T (v_j)$ mediante @cm-inversion y la función característica de Heston.
4. Formar el vector $bold(y)$ con los pesos de Simpson $w_j$.
5. Calcular $bold(hat(y))$ con la FFT de @alg-fft.
6. Obtener $C_T (k_u) approx e^(-alpha k_u) Re[hat(y)_u] \/ pi$ para $K_u = e^(k_u)$.

Si se prefiere centrar la malla en el precio inicial, basta tomar $k_u = ln[S_0] - b + Delta k (u - 1)$ y reemplazar $b$ por $b - ln[S_0]$ en el factor $e^(i b v_j)$.

#linebreak()
