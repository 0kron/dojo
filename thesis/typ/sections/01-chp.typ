= Introducción
#linebreak()

El problema de la correcta estimación de precios de mercado y evoluciones financieras es de crucial importancia para la economía. Existe una amplia variedad de modelos que buscan entender los tipos de fluctuaciones del mercado.

Con la publicación del modelo Black-Scholes @black1973pricing, se realizaron otros avances en la teoría de opciones. Sin embargo, para 1993 el más exitoso de los modelos seguía siendo la fórmula de Black-Scholes para el precio de la _call_ europea @bscall. Aun así, el modelo presentaba debilidades, como el sesgo (Rubinstein, 1985) o su rendimiento inferior en las opciones relacionadas con las tasas de cambio internacionales (Melino y Turnbull, 1990 y 1991) @hestonpaper.

El problema principal es que asume una volatilidad del mercado constante, como se puede observar en @bsequation. Este supuesto quedó en evidencia a partir de un acontecimiento particular @enow: el 19 de octubre de 1987, después denominado _Black Monday_, el índice Dow Jones cayó más de un veinte por ciento en un solo día. Desde entonces, es claro que las fluctuaciones de la volatilidad no son despreciables en el mercado.

En 1991, Stein y Stein @stein1991stock utilizaron un proceso aritmético de Ornstein-Uhlenbeck para modelar la volatilidad, sin asumir correlación de esta con el precio _spot_ del activo subyacente, por lo que su modelo no captura los efectos de asimetría que derivan de dicha correlación. Entonces, en 1993, Heston introdujo un modelo con solución de forma cerrada que garantiza varianzas no negativas e incorpora el efecto de apalancamiento (_leverage effect_) @enow. Esto quiere decir que la variable aleatoria que modela el precio del mercado es inversamente proporcional a la que modela la volatilidad.

El modelo de Heston (@hmodel) probó ser más efectivo que Black-Scholes en los contextos previamente descritos, pero presentaba el problema de que, a diferencia de este último, las funciones de probabilidad no permiten una computación directa $O(n)$ @carrmadan. Como el objetivo es tener una fórmula para la valuación de una opción _call_ europea, lo que se hace es, mediante una EDP, obtener las funciones características que la definen, y de ahí pasar a la esperanza bajo la medida de martingala. 

Es decir, se tiene una transformada de Fourier de la función de densidad de probabilidad, y por lo tanto podemos buscar aplicar el algoritmo descrito por Cooley y Tukey en 1965 @brunton, conocido como la _transformada rápida de Fourier_ (FFT), que es a su vez una manera computacionalmente eficiente de calcular la transformada discreta de Fourier (@dft-intro). Si bien la versión general de Cooley-Tukey es la que se usa hoy en día, ya se llevaba tiempo construyendo casos especiales; incluso Gauss, en 1805, formuló la FFT para interpolar las órbitas de los asteroides Pallas y Juno, formulación que precede al propio Fourier, quien anunció sus descubrimientos en 1807 y publicó la formalización en 1822 @brunton. 

Cuando en vez de observar cada una de las probabilidades que conforman la solución de Heston se considera la transformada de Fourier del precio de la _call_, se presenta un problema que veremos en la @condicion-square-integrable. Esto nos dice que debemos alterar nuestra ecuación del valor de la opción para poder aplicar la transformada de Fourier; este cambio fue propuesto por Carr y Madan en 1999 @carrmadan. Finalmente, veremos una implementación de la FFT (@alg-fft) y dedicaremos la última sección a comparativas y análisis a partir de este algoritmo.

#pagebreak()

= Modelos financieros
#linebreak()
Existe un gran número de modelos financieros para la valuación de opciones y de otros activos y derivados. Para los fines de esta exploración empezaremos con Black-Scholes, ya que de él parte nuestro modelo objetivo: el modelo con volatilidad estocástica de Heston. 

== Modelo de Black-Scholes <bsmodel>

Consideremos un agente que, para cada momento $t$, tiene un portafolio con valor $X(t)$. El mercado tiene una tasa de interés $r$ y existe un activo $S(t)$ modelado por un *movimiento browniano geométrico* con la ecuación

$ dif S(t) = alpha S(t) dif t + sigma S(t) dif W(t) $<bsequation>

Para cada tiempo $t$, el agente tiene una porción $Delta(t)$ de la acción, mientras que el resto del valor del portafolio ($X(t) - Delta(t)) S(t)$ es invertido en el mercado. A la ecuación @bsequation se le conoce como la *ecuación de Black-Scholes* @shreve. 

Debemos resaltar que este movimiento browniano considera el coeficiente del ruido multiplicativo como una constante, $sigma = "cte"$. En la interpretación del mercado financiero, este coeficiente $sigma$ representa la volatilidad del modelo; es decir, se asume la volatilidad como una constante respecto al tiempo y al precio $S(t)$.

=== Valuación de opciones call y put europeas

Podemos partir de la ecuación @bsequation para calcular el precio de las opciones europeas _put_ y _call_. Las fórmulas de $C(S_t, t)$ y $P(S_t, t)$ pueden obtenerse mediante la solución de la ecuación @bsequation con las siguientes condiciones de frontera: 

1. $C(0, t) = 0$ para todo $t$
2. $C(S, t) tilde S - K e^(-r(T-t))$ cuando $S -> infinity$
3. $C(S, T) = max{S - K, 0}$

Con esto se obtiene la fórmula para el precio de la opción _call_:

$ C(S_t, t) = N(d_+) S_t - N(d_-) K e^(-r(T-t)) $<bscall>

Y, basándonos en la paridad _put-call_ con el factor de descuento $e^(-r(T-t))$, se obtiene 

$ P(S_t, t) &= K e^(-r(T-t)) - S_t + C(S_t, t) \ 
            &= N(-d_-)K e^(-r(T-t)) - N(-d_+)S_t $<bsput>

Esto da el precio de la opción _put_ europea @shreve.

== Modelo de Heston <hmodel>

A diferencia de la ecuación @bsequation, partimos de que el precio del activo al tiempo $t$ sigue la siguiente función @hestonpaper:

$ dif S(t) = mu S dif t + sqrt(v(t)) S dif z_1 (t) $<hvalue>

Donde $z_1(t)$ es un movimiento browniano. Si la volatilidad $v(t)$ sigue un proceso de Ornstein-Uhlenbeck con reversión a la media $beta > 0$ y razón de ruido aditivo $delta >0$,

$ dif sqrt(v(t)) = -beta sqrt(v(t)) dif t + delta dif z_2(t) $<hinitvol>

Entonces, aplicamos el lema de Itô en búsqueda de $dif v(t)$: 

Tomemos $f(t, x) := x^2$, así tenemos que 

$ f(sqrt(v(t))) = v(t), (partial f(x)) / (partial t) = 0, (partial f(x)) / (partial x) = 2x, (partial^2 f(x)) / (partial x^2) = 2 $

Con lo que obtenemos 

$ dif f(t, x) &= ((partial f)/ (partial t) - beta x (partial f) / (partial x) + delta^2 / 2 (partial^2 f) / (partial x^2)) dif t + delta (partial f) / (partial x) dif z_2(t) \
  &= (0 - beta x (2x) + delta^2 / 2 (2)) dif t + delta (2x) dif z_2(t) \ 
  &= (delta^2 - 2 beta sqrt(v(t))^2) dif t + 2 delta sqrt(v(t)) dif z_2(t)
$ 

Y por lo tanto 

$ dif v(t) = (delta^2 - 2 beta v(t))dif t + 2 delta sqrt(v(t)) dif z_2(t) $

Esta ecuación se puede reordenar, con $kappa = 1/(2 beta)$, $theta = delta^2 / (2 beta)$ y $sigma = 2 delta$ como 

$ dif v(t) = kappa [theta - v(t)] dif t + sigma sqrt(v(t)) dif z_2(t) $<hvolatility>

Donde la ecuación @hvolatility coincide con el proceso usado por Cox, Ingersoll y Ross cuando adaptaron el modelo de Vasicek para evitar tasas de interés negativas @hestonpaper. En este caso, lo que se garantiza es una volatilidad $v(t) > 0$ para todo $t$, siempre y cuando se cumpla la condición de Feller $2 kappa theta >= sigma^2$, mismo que se traduce a $1/2 >= beta$ para la ecuación original @hinitvol.

Por lo general, se entiende por modelo de Heston el sistema formado por las ecuaciones @hvolatility y @hvalue.

Ahora, el modelo de Heston establece una correlación $rho$ entre $z_2(t)$ y $z_1(t)$. También asumimos una tasa de interés $r$ constante en el mercado. A falta de información en el modelo para poder valuar derivados, se utiliza un argumento común de Black-Scholes y Merton sobre arbitraje estándar: el valor de cualquier activo $U(S, v, t)$, incluyendo pagos acumulados, debe satisfacer la EDP 

$ 
1/2 v S^2 (partial^2 U) / (partial S^2) + rho sigma v S (partial^2 U)/(partial S partial v) &+ 1/2 sigma^2 v (partial^2 U)/(partial v^2) + r S (partial U) / (partial S) \ 
+ {kappa [theta - v(t)] &- lambda(S, v, t)}(partial U)/(partial v) - r U + (partial U) / (partial t) = 0
$<hpde>

Donde el término $lambda(S, v, t)$ representa el precio del riesgo de la volatilidad y debe ser independiente del activo particular. Dentro de $lambda$ se contiene información sobre la covarianza entre el cambio en la volatilidad y la tasa de crecimiento del consumo, y esta es proporcional a una correlación relativa al riesgo de inversión. Se puede pensar en esto como la inseguridad que se le añade al precio del activo dado su alto o bajo consumo y, por lo tanto, su relevancia en el mercado @hestonpaper.

=== Valuación de la opción call europea 

Las condiciones de frontera para la ecuación diferencial @hpde, en su solución de opción _call_ europea con precio de ejercicio $K$ y madurez $T$, son las siguientes:

1. $U(S, v, T) = max(0, S-K)$, definición de una opción _call_. 

2. $U(0, v, t) = 0$, es decir, no hay generación espontánea de valor.

3. $(partial U)/(partial S) (infinity, v, t) = 1$

4. $r S (partial U)/(partial S) (S, 0, t) + kappa theta (partial U)/(partial v) (S, 0, t) - r U(S, 0, t) + U_t(S, 0, t) = 0$<hprobapde>

5. $U(S, infinity, t) = S$


En aras de su cercanía con el modelo de Black-Scholes, se propone una solución 

$ C(S, v, t) = S P_1 - K e^(-r (T-t)) P_2 $<hproposal>

Donde $P_1, P_2$ son probabilidades; el primer factor es el valor presente del activo bajo el ejercicio óptimo, y el segundo es el valor presente del precio de ejercicio. Generalmente se ajusta el valor del activo con $x = ln[S]$. Sustituyendo @hproposal en la EDP @hpde, obtenemos que las probabilidades deben satisfacer, cada una, 

$ 
1/2 v (partial^2 P_j)/(partial x^2) &+ rho sigma v (partial^2 P_j) + 1/2 sigma^2 v (partial^2 P_j)/(partial v^2) \
&+ (r + u_j v) (partial P_j) / (partial x) + (a_j + b_j v) (partial P_j) / (partial v) + (partial P_j)/(partial P_t) = 0
$
Con $j in {1, 2}$ y con las variables 
$
u_1 = 1/2, "  " u_2 = -1/2,"  " a = kappa theta,"  " b_1 = kappa + lambda - rho sigma,"  " b_2 = kappa + lambda 
$
 
Además, por las condiciones de frontera, las probabilidades deben cumplir 
$ P_j (x, v, T; ln[K]) = bb(1)_({x >= ln[K]}) $
Es decir, al tiempo de vencimiento de la opción se tiene 
$ C(S, v, T) = S_T bb(1)_({S_T >= K}) - K bb(1)_({S_T >= K}) = max(0, S_T - K) $

Esto quiere decir que las probabilidades son tales que el precio de nuestro activo al término $T$ quede _in-the-money_. Explícitamente 

$ P_j (x, v, T; ln[K]) = Pr[x(T) >= ln[K] | x(t) = x, v(t) = v ] $

=== Funciones características de la probabilidad neutral al riesgo

Si bien las probabilidades no tienen solución inmediata, sus funciones características satisfacen la misma ecuación diferencial parcial @hprobapde, lo que provoca que deban cumplir la condición terminal 
$ f_j (x, v, T; u) = e^(i u x) $ 
Con esto, la función característica de cada una de las probabilidades es 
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

$ P_j (x, v, T; ln[K]) = 1/2 + 1/pi integral_0^infinity Re[(e^(-i u ln[K]) f_j (x, v, T;u))/(i u)] dif u $<hprobability>

Finalmente, en el artículo original de Heston, se tiene que la solución para la opción _call_ europea está formada por las ecuaciones @hproposal, @hcharacteristic y @hprobability @enow, las cuales pueden aproximarse computacionalmente.

#linebreak()
