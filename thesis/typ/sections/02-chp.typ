= Introducción a la transformada rápida de Fourier (FFT)<intro-fft>
#linebreak()

Ya quedó establecido que, bajo el modelo de Heston (@hvalue, @hvolatility), el precio de una opción _call_ europea puede escribirse como una combinación de dos probabilidades neutrales al riesgo, $P_1$ y $P_2$. Ahora, esta evaluación numérica tiene dos problemas señalados por Carr y Madan @carrmadan: primero, el costo considerable de calcular dos integrales para cada precio de ejercicio $K$ y, segundo, que la descomposición del precio de la opción en elementos probabilísticos presenta complicaciones numéricas en las discontinuidades de los _payoffs_. Esto último se tratará a fondo en la @condicion-square-integrable.

En respuesta a esto, bajo ciertas condiciones @brunton de nuestra función, la _transformada rápida de Fourier_, también llamada FFT, permite obtener, dada la función característica $f_j$, el precio de la opción para un vector de precios $K$, pasando de una solución $O(n^2)$ a una $O(n log n)$.


== Series de Fourier

Usando el producto interno hermitiano @brunton para dos funciones $f$ y $g$ con dominio en $[a, b]$

$ chevron f(x), g(x) chevron.r = integral_a^b f(x) overline(g)(x) dif x $

Entonces, la norma de la función queda establecida bajo el producto interno como
$ ||f||_2 = (chevron f, f chevron.r )^(1/2) = (integral_a^b f(x)overline(f)(x) dif x)^(1/2) $

El conjunto de las funciones con norma acotada define el conjunto de las funciones de cuadrado integrable, también llamado $L^2 ([a, b])$. Con esto dicho, tenemos el resultado fundamental: si $f:[-pi , pi] -> RR$ es una función periódica y suave por partes, se puede escribir $f$ como una suma infinita de cosenos y senos: 

$ f(x) = a_0 / 2 + sum_(n=1)^infinity [a_n cos(n x) + b_n sin(n x)] $<fourier-series>

donde los coeficientes se calculan mediante las proyecciones

$ a_n = 1/pi integral_(-pi)^(pi) f(x) cos(n x) dif x, quad b_n = 1/pi integral_(-pi)^(pi) f(x) sin(n x) dif x. $

Cuando $f$ tiene contradominio en $CC$, lo cual usaremos a partir de ahora, podemos sustituir la suma de senos y cosenos por $e^(i n x)$. La serie adopta entonces la forma compacta

$ f(x) = sum_(n=-infinity)^infinity c_n e^(i n x),quad quad c_n = 1/(2 pi) integral_0^(2 pi) f(x) e^(-i n x) dif x. $<fourier-complex>

Ahora, la base infinita de las funciones $psi_k = e^(i n x)$, para $n in ZZ$, nos permite ver que esta nueva escritura de $f$ es un cambio de coordenadas análogo a los cambios de coordenadas con bases finitas: 

$ f(x) = sum_(n = -infinity)^infinity c_n psi_n (x) =  1/(2 pi) sum_(n = -infinity)^infinity chevron f(x), psi_n (x) chevron.r psi_n(x) $

Con la observación de que, para todo $n in ZZ$, $||psi_n||^2 = 2 pi$.

Es aquí donde nos podemos preguntar qué tanto podemos realmente extender la noción de periodicidad de $f$ o, en otras palabras, cómo podemos aumentar el dominio de $f$. 


== Transformada de Fourier

De manera generalizada, para $f in L^2([-L, L))$ tenemos que la serie de Fourier se ve como 
$ f(x) = sum_(n = -infinity)^infinity c_n e^(i n pi x \/ L) $

Con los coeficientes dados por 
$ c_n = 1/(2 L) integral_(-L)^L f(x) e^(- i n pi x \/ L) dif x $

y podemos llamar frecuencia a $omega_n = n pi \/ L$. 

Ahora, si hacemos que $L -> infinity$, la *transformada de Fourier* @brunton se define como

$ hat(f)(omega) = cal(F)(f(x)) = integral_(-infinity)^infinity f(x) e^(-i omega x) dif x, $<fourier-transform>

y la transformada inversa permite recuperar la función original:

$ f(x) = cal(F)^(-1) (hat(f)(omega)) = 1/(2 pi) integral_(-infinity)^infinity hat(f)(omega) e^(i omega x) dif omega. $<fourier-inverse>



== Transformada discreta de Fourier<dft-intro>

Es claro que, computacionalmente, la integral de la transformada y la de su inversa no se evalúan de forma continua, sino que se discretizan. Entonces, partamos de que tenemos los datos 
$ bold(f) = [f_1, f_2, f_3, dots, f_n], $ 

y a partir de estos datos definimos entonces la DFT como

$ hat(f)_k = sum_(n=0)^(n-1) f_j e^(-i 2 pi j k \/ n), quad k = 0, ..., n-1. $<dft>

y la transformada discreta inversa (iDFT) está dada por

$ f_k = 1/n sum_(n=0)^(n-1) hat(f)_j e^(i 2 pi j k \/ n) $<idft>

Esto es equivalente a la multiplicación matricial: 

$ mat(delim: "[", hat(f)_1;  hat(f)_2;hat(f)_3; dots.v; hat(f)_n) = 
mat(delim: "[",
1, 1, 1, dots, 1;
1, omega_n, omega_n^2, dots, omega_n^(n-1);
1, omega_n^2, omega_n^4, dots, omega_n^(2(n-1));
dots.v, dots.v, dots.v, dots.down, dots.v;
1, omega_n^(n-1), omega_n^(2(n-1)), dots, omega_n^((n-1)^2)
) mat(delim: "[", f_1;  f_2;f_3; dots.v; f_n)
$

Con esta multiplicación, podemos observar que calcular el vector $bold(hat(f))$ requiere $n$ operaciones por cada una de sus $n$ entradas; es decir, tiene complejidad $O(n^2)$.


== Algoritmo de la FFT<alg-fft>

La _Fast Fourier Transform_ (FFT) es un algoritmo que calcula la DFT en $O(n log n)$ operaciones, explotando la estructura de simetría y periodicidad de las raíces de la unidad $omega_n^(i)$. La versión más común, la FFT de Cooley-Tukey, requiere que $n = 2^k$ para alguna $k in NN$ @brunton. A partir de esto descompone recursivamente la DFT de tamaño $n$ en dos DFT de tamaño $n/2$: una para los índices pares y otra para los impares. 

Digamos que tenemos $n = 2^k$. Entonces, con $F_n$ la matriz tal que $bold(hat(f)) = F_n bold(f)$, se cumple la equivalencia 

$ bold(hat(f)) = F_n bold(f) =  
mat( delim: "[",
  I_(n/2), -D_(n/2);
  I_(n/2), -D_(n/2);
) 
mat( delim: "[",
  F_(n/2), 0;
  0, F_(n/2);
) 
mat( delim: "[",
  f_"pares"; 
  f_"impares";
)
$

Con esta propiedad podemos construir la FFT de manera recursiva, reduciendo a la mitad el tamaño del problema en cada paso recursivo y haciendo $log_2 n$ reducciones, cada una con a lo más $n$ operaciones de multiplicación. Finalmente, el algoritmo tiene complejidad $O(n log n)$.


#figure(
  block(
    width: 100%,
    stroke: 1pt + luma(120),
    clip: true,
    raw(
      read("../../src/fft.py"),
      lang: "python",
      block: true,
    ),
  ),
  caption: [
    Implementación recursiva de la FFT y su inversa. La iFFT aplica el factor $1\/n$ una única vez, en el nivel superior, para ajustar sin acumular divisiones en la recursión.
  ],
  supplement: "Código",
) <fft-code>
#linebreak()
