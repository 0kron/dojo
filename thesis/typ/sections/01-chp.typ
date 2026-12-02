= Introducción
#linebreak()

El problema de la correcta estimación de precios de mercado y evoluciones financieras es de crucial importancia para la economía. Existe una amplia variedad de modelos que buscan entender los tipos de fluctuaciones del mercado.

Con la publicación del modelo Black-Scholes (@bsmodel), otros avances a la teoría de opciones fueron realizados. Pero para 1993, el más exitoso de los modelos seguía siendo la fórmula Black-Sholes para el precio de la Call Europea @bscall. Pero el modelo presentaba sus debilidades, como sesgo (Rubinstein, 1985), o su rendimiento inferior en las opciones relacionadas a las tazas de cambio internacionales (Melino y Turnull, 1990 y 1991). 

Pero el problema principal es que asume una volatilidad del mercado constante, como se puede observar en @bsequation. Esto fue probado como falso a partir de un acontecimiento particular (Enow, 2025), el 19 de Octubre de 1987, después denominado Black Monday, cuando el índice DOW Jones cayó más de un veinte porcierto en el mismo día. Desde entonces, es claro que las fluctuaciones de la volatilidad no son despreciables en el mercado.

En 1991, Stein & Stein, utilizaron un proceso aritmético Ornstein-Uhlenbeck para modelar la volatilidad, sin asumir correlación de la misma con el precio spot del activo subyacente, esto no captura los efectos de la asimetría que derivan de una correlación. Entonces, en 1993, Heston introdujo un modelo con solución de forma cerrada que garantiza varianzas no negativas, e incorpora el "leverage effect" (Enow, 2025), apalancamiento en español. Lo que quiere decir que la variable aleatoria que modela el precio del mercado es inversamente proporcional a la que modela la volatilidad.

El modelo de Heston (@hmodel) probó ser más efectivo que Black-Scholes en los contextos previamente descritos, pero presentaba el problema que al contrario de este primero, las funciones de probabilidad no permiten una computación directa $O(n)$. Como el objetivo es tener una fórmula para la valuación de una opción europea call, lo que se hace es, mediante una EDP se obtienen las funciones características que definen a la misma, y de ahí se pasa a la esperanza de martingala. 

Es decir, se tiene una transformada de Fourier de la función de densidad de probabilidad. Y por lo tanto podemos buscar aplicar el algoritmo descrito por Cooley y Tuckey en 1965, conocido como la _Transformada rápida de Fourier_ (FFT), el cual es a su vez una manera computacionalmente eficiente de computar la Transformada Discreta de Fourier (@dft-intro). Donde si bien la versión general de Cooley-Tukey es la que se usa hoy en día, se llevaba un tiempo construyendo casos especiales e incluso Gauss en 1805 formuló la FFT para aproximar los asteroides Pallas y Juno; formulación que precede al propio Fourier que anunció sus descubrimientos en 1807 y publicó la formalización en 1922 (Brunton, Kutz, 2017). 

Cuando en vez de observar cada una de las probabilidades que conforman la solución de Heston se considera a la transformada de Fourier del precio del call, se presenta un problema que veremos en la @condicion-square-integrable. Esto nos dice que debemos alterar nuestra ecuación del valor de la opción para poder aplicar la transformada de Fourier. Este cambio fue propuesto por Carr y Madan en 1999. Finalmente, veremos una implementación de la FFT, @alg-fft, y dedicaremos la última sección a comparativas y análisis a partir de este algorítmo.

#pagebreak()

= Modelos Financieros
#linebreak()
Existe un gran número de modelos financieros para la valuación de opciones y otros activos y derivados. Para fines de esta exploración empezaremos con Black-Scholes dado que de él parte nuestro modelo objetivo, el modelo con volatilidad estocástica de Heston. 

== Black-Scholes <bsmodel>

Considrando a un agente, que para cada momento $t$ tiene un portafolio con precio $X(t)$. Donde el mercado tiene un interés $r$, tenemos un activo $S(t)$ modelado por un *Movimiento Browniano Geométrico* con la ecuación

$ d S(t) = alpha S(t) d t + sigma S(t) d W(t) $<bsequation>

Para cada tiempo $t$, el agente tiene una porción $Delta(t)$ de la acción, mientras que el resto del valor del portafolio ($X(t) - Delta(t)) S(t)$ es invertido en el mercado. A la ecuación @bsequation se le conoce como la *Ecuación de Black-Scholes*. 

Debemos resaltar que este movimiento browniano considera al coeficiente del ruido multiplicativo como una $sigma = "cte"$. En interpretación del mercado financiero esta razón $sigma$ significa la volatilidad del modelo, es decir, se asume la volatilidad como una constante respecto al tiempo y al precio $S(t)$.

=== Opciones Call y Put Europeas

Podemos partir de la ecuación @bsequation para tener el cálculo de las opciones europeas put y call. Donde las fórmulas de $C(S_t, t)$ y $P(S_t, t)$ pueden ser obtenidas mediante la solucióñ a la ecuación @bsequation con las siguientes condiciones de frontera: 

1. $C(0, t) = 0$ para todo $t$
2. $C(S, t) tilde S - K e^(-r(T-t))$ cuando $S -> infinity$
2. $C(S, T) = max{S - K, 0}$

Con esto se obtiene la fórmula para el precio de la opción call: 

$ C(S_t, t) = N(d_+) S_t - N(d_-) K e^(-r(T-t)) $<bscall>

Y basándonse en la paridad put-call con el factor de descuento $e^(-r(T-t))$ se obtiene 

$ P(S_t, t) &= K e^(-r(T-t)) - S_t + C(S_t, t) \ 
            &= N(-d_-)K e^(-r(T-t)) - N(-d_+)S_t $<bsput>

Para las opciones put europeas.

== Heston <hmodel>

Al contrario de @bsequation, partimos que el precio del activo al tiempo $t$ sigue la siguiente funcion

$ d S(t) = mu S d t + sqrt(v(t)) S d z_1 (t) $<hvalue>

Donde $z_1(1)$ es un movimiento Browniano. Si la volatilidad $v(t)$ sigue un proceso de Ornstein-Uhlenbeck con reversión a la media $beta > 0$ y razón de ruido aditivo $delta >0$,

$ d sqrt(v(t)) = -beta sqrt(v(t)) d t + delta d z_2(t) $<hinitvol>

Entonces, aplicamos el Lemma de Itô en búsqueda de $d v(t)$: 

Tomémos $f(t, x) := x^2$, así tenemos que 

$ f(sqrt(v(t))) = v(t), (partial f(x)) / (partial t) = 0, (partial f(x)) / (partial x) = 2x, (partial^2 f(x)) / (partial x^2) = 2 $

Con lo que obtenemos 

$ d f(t, x) &= ((partial f)/ (partial t) - beta x (partial f) / (partial x) + delta^2 / 2 (partial^2 f) / (partial x^2)) d t + delta (partial f) / (partial x) d z_2(t) \
  &= (0 - beta x (2x) + delta^2 / 2 (2)) d t + delta (2x) d z_2(t) \ 
  &= (delta^2 - 2 beta sqrt(v(t))^2) d t + 2 delta sqrt(v(t)) d z_2(t)
$ 

Y por lo tanto 

$ d v(t) = (delta^2 - 2 beta v(t))d t + 2 delta sqrt(v(t)) d z_2(t) $

Misma que se puede reordenar, con $kappa = 1/(2 beta)$, $theta = delta^2 / (2 beta)$ y $sigma = 2 delta$ como 

$ d v(t) = kappa [theta - v(t)] d t + sigma sqrt(v(t)) d z_2(t) $<hvolatility>

Donde @hvolatility, coincide con el proceso usado por Cox, Ingresoll y Ross cuando adaptaron el modelo de Vasicek para no tener tazas de interés negativas. En este caso, lo que se garantiza es una volatilidad $v(t) > 0$ para todo $t$, siempre y cuando se cumpla la condición de Feller $2 kappa theta >= sigma^2$, mismo que se traduce a $1/2 >= beta$ para la ecuación original @hinitvol.

Por lo general, se habla que el modelo de Heston son las ecuaciones @hvolatility y @hvalue.

Ahora, en el modelo Heston establece la correlación $rho$ entre $z_2(t)$ y $z_1(t)$. Y también asumimos un interés en el mercado $r$ constante. A falta de información en el modelo para poder valuar ejercicios, se utiliza un argumento común de Black-Scholes y Merton sobre arbitraje estándar: El valor de cualquier activo $U(S, v, t)$, incluyendo pagos acumulados debe satisfacer la PDE 

$ 
1/2 v S^2 (partial^2 U) / (partial S^2) + rho sigma v S (partial^2 U)/(partial S partial v) &+ 1/2 sigma^2 v (partial^2 U)/(partial v^2) + r S (partial U) / (partial S) \ 
+ {kappa [theta - v(t)] &- lambda(S, v, t)}(partial U)/(partial v) - r U + (partial U) / (partial t) = 0
$<hpde>

Donde el termino $lambda(S, v, t)$, representa el precio del riesgo de la volatilidad y debe de ser independiente al activo particular. Se contiene dentro de $lambda$ información sobre la covarianza entre el cambio en la volatilidad y la razón de consumo del activo, y esto proporcional a una correlación relativa al riesgo de inversión. Se puede pensar en esto, como la inseguridad que se le añade al precio del activo dado su alto o bajo consumo, y por lo tanto relevancia en el mercado.

=== Opción Call Europea 

Las condiciones de frontera para la ecuación diferencial @hpde, en su solución de opción call europea con precio de ejercicio $K$ en madurez $T$ son las siguientes:

1. $U(S, v, T) = max(0, S-K)$, definición de una opción call. 

2. $U(0, v, t) = 0$, es decir, no hay generación espontánea de valor.

3. $(partial U)/(partial S) (infinity, v, t) = 1$

4. $r S (partial U)/(partial S) (S, 0, t) + kappa theta (partial U)/(partial v) (S, 0, t) - r U(S, 0, t) + U_t(S, 0, t) = 0$<hprobapde>

5. $U(S, infinity, t) = S$


En pos de su cercanía al modelo Black-Scholes, se propone una solución 

$ C(S, v, t) = S P_1 - K e^(-r (T-t)) P_2 $<hproposal>

Donde $P_1, P_2$ son probabilidadedes, y el primer factor es el valor presente del activo bajo el ejercicio óptimo, y el segundo es el valor presente del precio de ejercicio. Generalmente se ajusta el valor del activo con $x = ln[S]$. Sustituyendo @hproposal, en la PDE @hpde, obtenemos que las probabilidades deben satisfacer cada una 

$ 
1/2 v (partial^2 P_j)/(partial x^2) &+ rho sigma v (partial^2 P_j) + 1/2 sigma^2 v (partial^2 P_j)/(partial v^2) \
&+ (r + u_j v) (partial P_j) / (partial x) + (a_j + b_j v) (partial P_j) / (partial v) + (partial P_j)/(partial P_t) = 0
$
Con $j in {1, 2}$. Y con las variables 
$
u_1 = 1/2, "  " u_2 = -1/2,"  " a = kappa theta,"  " b_1 = kappa + lambda - rho sigma,"  " b_2 = kappa + lambda 
$
 
Además, por las condiciones de frontera, las probabilidades deben de cumplir 
$ P_j (x, v, T; ln[K]) = bb(1)_({x >= ln[K]}) $
Es decir, al tiempo de vencimiento de la opción sigue 
$ C(S, v, T) = S_T bb(1)_({S_T >= K}) - K bb(1)_({S_T >= K}) = max(0, S_T - K) $

Esto quiere decir que las probabilidades, son tales que el precio de nuestro activo al término $T$ queden *in-the-money*. Explícitamente 

$ P_j (x, v, T; ln[K]) = Pr[x(T) >= ln[K] | x(t) = x, v(t) = v ] $

=== Funciones características de la probabilidad neutral al riezgo

Si bien las probabilidades no tienen solución inmediata. Las funciones características de ellas satisfacen la misma ecuación diferencial parcial @hprobapde, lo que provoca que deban cumplir la condición terminal 
$ f_j (x, v, T; u) = e^(i u x) $ 
Con esto a función característica de cada una de las probabilidades es 
$ f_j (x, v, t; u) = e^(C(T-t; u) + D(T-t; u)v +i u x) $<hcharacteristic>
Donde 
$
C(tau; u) &=  r u i delta t + a/sigma^2 {(b_j - rho sigma u i + d)tau - 2 ln[(1- g e^(d tau))/(1 - g)]} \
D(Delta t; u) &= (b_j - rho sigma u i + d)/sigma^2 [(1- e^(d tau))/(1 - g e^(d tau))] 
$
#linebreak()

y 

$
g &= (b_j - rho sigma u i + d)/(b_j - rho sigma u i - d)
d &= sqrt((rho sigma u i - b_j)^2 - sigma^2 (2 u_j u i - u^2))
$

Y con esta función característica, como se elaborará más a fondo en la siguiente sección, se puede utilizar la parte real de su transformada de Fourier para obtener la probabilidad deseada con: 

$ P_j (x, v, T; ln[K]) = 1/2 + 1/pi integral_0^infinity Re[(e^(-i u ln[K]) f_j (x, v, T;u))/(i u)] d u $<hprobability>

Finalmente, en el paper original de Heston, se tiene que la solución para la opción call europea es formada por las ecuaciones @hproposal, @hcharacteristic y @hprobability. Donde estas pueden ser aproximadas computacionalmente.

#linebreak()
