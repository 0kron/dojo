= Valuación de Opciones con FFT
#linebreak()
Ya con el entendimiento del modelo de Heston, y el funcionamiento de la transformada rapida de Fourier, podemos empezar recordando como se usa la versión analítica al momento de deducir las funciones explícitas para las probabilidades $P_1, P_2$ en el modelo de Heston, ver la ecuación @hprobability.
 
En 1999, Carr y Madan publicaron un paper titulado "Option valuation using the fast Fourier transform", en el cual a partir de la característica de la variable aleatoria de todo el activo, encuentra la manera eficiente de poder usar una transformada de Fourier general a la valuación completa de la opción y no solo de sus elementos.


== Repaso del modelo y la función característica

Partamos de lo siguiente, toda variable aleatoria $X$ tiene asociada una función, llamada *función característica* $phi_X:RR -> CC$, tal que

$ phi_X (t) = EE[e^(i t X)] $

Es claro ver que si $X$ tiene una función generadora de momentos, entonces 

$ phi_X (-i t) = EE[e^(i(-i t) X)] = EE[e^(t X)] = M_X (t) $

Más aún, por el teorema del estadístico inconsciente, tenemos

$ EE[e^(i t X)] = integral_RR e^(i t x) f_X (x) d x = phi_X (t) $<char-pdf>
Implicando esto, por la definición de la transformada de Fourier @fourier-transform y @fourier-inverse, que 
$ phi_X (-t) = cal(F)(f_X (x)), quad f_X(x) = cal(F)^(-1) (phi_X (t)) $

Con esto, tenemos suficiente herramienta para entender el paso de @hcharacteristic a @hprobability, es decir, se aplicó la inversa de Fourier y se llevó a su valor real.

En el caso del análisis pertinente a la valuación de la opción europea call, nos tomamos nuevamente la función característica del log-precio, es decir $x = ln[S_T]$. Con lo que podemos empezar con la característica 
$ phi_T (u) := EE[e^(i u x)] $

Y aplicando la fórmula de Gil-Pelaez (1953), obtenemos las siguientes fórmulas para $P_(1, 2)$ de @hproposal:

$ 
Pi_2 = P_2 = Pr[z >= ln[K]] &= 1/2 + 1/pi integral_0^infinity Re[(e^(-i u k) phi_T (u))/(i u)] d u \ 
Pi_1 &= 1/2 + 1/pi integral_0^infinity Re[(e^(-i u k) phi_T (u - 1))/(i u phi_T (-i))] d u
$

#linebreak()

Con lo que Carr-Madan reescribe @hproposal, como 
$ C = S Pi_1 - K e^(-r T) Pi_2 $

== Condición de cuadrado integrable<condicion-square-integrable>

Como vimos en la dedución de la transformada de Fourier, tenemos de requisito para toda función a la que le apliquemos $cal(F)$, que esta sea cuadrado integrable, es decir que $||f||_2 < infinity$. Observemos que si pudieramos obtener la tranformada de Fourier del precio de la call, entonces bajo el parámetro del precio de ejercicio

$ hat(C)(u) = integral_(-infinity)^infinity e^(-i u k) C(k) d k $

Y en $u = 0$, 

$ hat(C)(0) = integral_(-infinity)^infinity C(k) d k $

Cuando $k -> -infinity$, dado que $k = ln[K]$, entonces esto implica que $K -> 0$, y que a su vez como $C = max(0, S_T - K)$ entonces $C(k) -> S_T$, ahora, 

$ lim_(K -> 0^+) C_T (k) = e^(-r T) EE[S_T] = EE[e^(-r T) S_T] = S_0 $

Dado que la esperanza está bajo la distribución de probabilidad neutral al riesgo y por lo tanto cumple ser una martingala y de ahí la última igualdad. Así existe un $R>0$ tal que con $k < -R$ se cumple que $C(k) >= S_0 / 2$, y por lo tanto

$ integral_(-infinity)^infinity C(k) d k >= integral_(-infinity)^(-R) S_0/2 d k = infinity $

Es decir, la norma $||C||_2$ no está acotada y por lo tanto no podemos obtener la transformada de Fourier del call. Carr y Madan (1999) resuelven este obstáculo introduciendo un _factor de amortiguamiento_ exponencial. Se define el precio del call modificado como

$ C_T^alpha (k) = e^(alpha k) C_T(k), quad alpha > 0. $<damped-call>

Para un rango adecuado de valores positivos de $alpha$, la función $C_T^alpha (k)$ decae exponencialmente tanto en $k -> -infinity$ como en $k -> +infinity$, y por tanto es cuadráticamente integrable. La condición precisa es que el momento de orden $alpha + 1$ del activo subyacente sea finito:

$ EE[S_T^(alpha + 1)] < infinity. $<alpha-condition>

En el modelo de Heston, esta condición se traduce en una restricción sobre la volatilidad de la varianza y los parámetros de reversión a la media. Se aclara que debe de encontrase una cota superior para la esperanza de @alpha-condition, y con esta, una buena elección para $alpha$ es un cuarto de esta cota superior (Carr, Madan, 1999).

== Valuación de Call con Fourier

Tengamos un preámbulo, dada la propiedad descrita en @char-pdf, la equivalencia entre la densidad de probabilidad y la función característica de la misma variable aleatoria, entonces si bajo el log-precio, tenemos la densidad de probabilidad neutral al riesgo $q_T (x)$, entonces 

$ phi_T (u) = integral_(-infinity)^infinity e^(i u x) q_T (x) d x $

Mientras que también tenemos
$ C_T (k) = integral_k^infinity e^(-r T) (e^x - e^k) q_T (x) d x $

Con el factor de amortiguamiento $e^(alpha k)$ introducido en @damped-call, la función $C_T^alpha (k)$ sí admite transformada de Fourier. Esta se calcula analíticamente en términos de $phi_T$ partiendo de la definición

$ psi_T(v) = integral_(-infinity)^infinity e^(i v k) C_T^alpha (k) d k = integral_(-infinity)^infinity e^((alpha + i v) k) C_T (k) d k, $

y sustituyendo la representación integral del call,

$ psi_T(v) = e^(-r T) integral_(-infinity)^infinity e^((alpha + i v) k) integral_k^infinity (e^x - e^k) q_T (x) d x d k. $

Intercambiando el orden de integración

$ psi_T(v) = e^(-r T) integral_(-infinity)^infinity integral_(-infinity)^y e^((alpha + i v) k) (e^y - e^k) d k f_Y(y) d y. $

Evaluando la integral interior,

$ integral_(-infinity)^y e^((alpha + i v) k) (e^y - e^k) d k
&= e^y integral_(-infinity)^y e^((alpha + i v) k) d k - integral_(-infinity)^y e^((alpha + i v + 1) k) d k \
&= e^y (e^((alpha + i v) y))/(alpha + i v) - (e^((alpha + i v + 1) y))/(alpha + i v + 1) \
&= (e^((alpha + i v + 1) y))/(alpha + i v) - (e^((alpha + i v + 1) y))/(alpha + i v + 1) \
&= (e^((alpha + i v + 1) y))/((alpha + i v)(alpha + i v + 1)). $

Sustituyendo este resultado en la expresión de $psi_T(v)$,

$ psi_T(v) = (e^(-r T))/((alpha + i v)(alpha + i v + 1)) integral_(-infinity)^infinity e^((alpha + 1 + i v) y) f_Y(y) d y. $

La integral restante es una evaluación de la función característica en un argumento desplazado:

$ integral_(-infinity)^infinity e^((alpha + 1 + i v) y) f_Y(y) d y = EE[e^(i (v - i (alpha + 1)) Y)] = phi_T(v - (alpha + 1) i). $

Por tanto, la transformada de Fourier del call amortiguado es

$ psi_T(v) = (e^(-r T) phi_T(v - (alpha + 1) i))/((alpha + i v)(alpha + i v + 1)). $

Observando que $(alpha + i v)(alpha + i v + 1) = alpha^2 + alpha - v^2 + i (2 alpha + 1) v$, se obtiene finalmente

$ hat(C)_T^alpha(v) = integral_(-infinity)^infinity e^(i v k) C_T^alpha(k) d k = (e^(-r T) phi_T(v - (alpha + 1) i))/(alpha^2 + alpha - v^2 + i (2 alpha + 1) v). $<carr-madan-transform>

=== Inversión y la fórmula de Carr-Madan

La aplicación de la transformada inversa recupera el precio del call original:

$ C_T (k) = e^(-alpha k)/(2 pi) integral_(-infinity)^infinity e^(-i v k) hat(C)_T^alpha(v) d v. $<carr-madan-inverse>

Debido a que $C_T (k)$ es real, tomaremos simplemente:

$ C_T (k) = e^(-alpha k)/pi integral_0^infinity Re[e^(-i v k) hat(C)_T^alpha(v)] d v. $<carr-madan-real>

Esta es la _fórmula de Carr-Madan_. Tiene la ventaja con respecto a las descomposiciones de $P_1, P_2$, dado que basta con una sola integral obtener el precio del call dado el precio del ejercicio.  Ahora, dado que tenemos ##############

Su ventaja sobre la descomposición en $P_1$ y $P_2$ es que requiere una sola integral —y, por tanto, una sola función característica— para obtener el precio de un call para un strike dado. Pero la ganancia decisiva aparece cuando se aplica la FFT: discretizando la integral en una grilla de frecuencias $v_j = eta (j-1)$ y una grilla de log-strikes $k_u = -b + lambda (u-1)$, con la restricción $lambda eta = 2 pi \/ N$, la ecuación @carr-madan-real se convierte en una suma que tiene exactamente la forma de la DFT inversa:

$ C_T (k_u) approx e^(-alpha k_u) / pi sum_(j=1)^N e^(-i 2 pi / N (j-1)(u-1)) e^(i b v_j) hat(C)_T^alpha(v_j) eta. $<carr-madan-fft>

La FFT calcula esta suma para todos los $u = 1, ..., N$ simultáneamente. En el contexto del modelo de Heston, la función característica $phi_T$ ya se conoce en forma cerrada, de modo que la secuencia de entrada de la FFT se construye evaluando la ecuación @carr-madan-transform en $v_j - (alpha + 1) i$. El resultado es un vector de precios de calls para $N$ strikes distintos, obtenido con una sola llamada a la FFT.

Para el modelo de Heston, la elección típica de parámetros numéricos es $N = 2^12$ o $2^13$, $alpha = 1.5$ y un rango de integración $b$ que cubra los strikes de interés (por ejemplo, $b = 200$ para un activo con $S_0 = 100$). Los precios de las opciones put se recuperan a partir de los precios de los calls mediante la paridad put-call, que en el contexto de Heston viene dada por

$ P(S, v, t) = C(S, v, t) - S + K e^(-r (T-t)), $

de modo que no es necesario una segunda transformada. Con esto se cierra el ciclo: desde las series de Fourier hasta la FFT, el cambio de Carr-Madan proporciona el mecanismo que hace computacionalmente viable la calibración y el pricing del modelo de Heston en la práctica.

#linebreak()
