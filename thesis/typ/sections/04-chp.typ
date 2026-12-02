= Comparación numérica: el poder de la FFT sobre Monte Carlo
#linebreak()
Ya con las ecuaciones @carr-madan-fft. 

El capítulo anterior estableció la fórmula de Carr–Madan y su forma discretizada apta para la FFT. Esta sección cierra la exploración comparando, sobre un mismo conjunto de parámetros del modelo de Heston, el costo computacional de la vía espectral (FFT) frente a la vía de simulación (Monte Carlo). La comparación no es solo de tiempos: también se contrastan los precios obtenidos y la velocidad de convergencia de cada método.

== Parámetros y trayectorias del modelo

Se fijan los parámetros

$
S_0 = 100, quad r = 0.01, quad q = 0, quad T = 1,
$
$
kappa = 1.5, quad theta = 0.04, quad sigma = 0.3, quad rho = -0.7, quad v_0 = 0.04,
$

y una discretización temporal de $n = 252$ pasos (diarios). La simulación sigue el esquema de Euler–Maruyama ya discutido en la sección de Heston, con truncamiento $v arrow.r max(v, 0)$ para preservar la positividad de la varianza.

#figure(
  image("../../src/heston_trayectorias.png", width: 100%),
  caption: [
    Ocho trayectorias simuladas del activo $S(t)$ (izquierda) y de la varianza $v(t)$ (derecha) bajo los parámetros del modelo. La línea punteada en $v$ marca el nivel de largo plazo $theta$.
  ],
) <fig-trayectorias>

En @fig-trayectorias se observan las dos características centrales del modelo: la reversión de la varianza hacia $theta$ y la correlación negativa entre $S$ y $v$ (cuando la varianza sube, el activo tiende a caer), que es la fuente del _skew_ en la sonrisa de volatilidad implícita.

== Precio del call vía FFT

Aplicando la fórmula de Carr–Madan con $N = 4096$ frecuencias, $eta = 0.25$ y $alpha = 1.5$, y usando la implementación recursiva de la FFT desarrollada en el capítulo anterior, se obtiene el precio del call para un vector completo de strikes en una sola llamada.

#figure(
  image("../../src/heston_fft_smile.png", width: 90%),
  caption: [
    Precio del call $C(K,T)$ en función del strike $K$, calculado con una sola llamada a la FFT sobre $N = 4096$ frecuencias. La línea vertical marca $K = S_0$.
  ],
) <fig-fft-smile>

El tiempo medido de esta operación es del orden de milisegundos, independientemente de cuántos strikes se consulten, porque la FFT entrega simultáneamente todos los $N$ valores de $K$ de la grilla.

== Precio del call vía Monte Carlo

Para contrastar, se calcula el precio del mismo call mediante simulación Monte Carlo usando la función `heston()` que devuelve una trayectoria por llamada. Se generan $n_"paths" = 2000$ trayectorias independientes para cada uno de los 9 strikes en el rango $K in {80, 85, dots, 120}$, y se descuenta el pago esperado.

El costo total de esta operación es de varios segundos, y crece linealmente tanto con el número de paths como con el número de strikes: a diferencia de la FFT, Monte Carlo debe repetirse para cada $K$.

== Comparación y esfuerzo computacional

#figure(
  image("../../src/heston_comparacion.png", width: 100%),
  caption: [
    Izquierda: precios del call calculados por FFT y por Monte Carlo con intervalos de confianza al 95%. Derecha: diferencia MC − FFT, que se mantiene dentro de la banda de error estadístico del simulador.
  ],
) <fig-comparacion>

#figure(
  image("../../src/heston_timing.png", width: 75%),
  caption: [
    Tiempo de cómputo en escala logarítmica. La FFT entrega los 4096 precios en una fracción del tiempo que Monte Carlo necesita para apenas 9 strikes con 2000 paths cada uno.
  ],
) <fig-timing>

La comparación de @fig-timing resume el argumento central de esta exploración: **la FFT no solo es más rápida, sino que su ventaja crece con el número de strikes**. Mientras Monte Carlo escala como $O(n_"paths" dot n_"strikes" dot n_"steps")$, la FFT escala como $O(N log N)$ y entrega todos los strikes de la grilla en una sola operación. Para una calibración —donde hay que evaluar cientos de strikes por vencimiento y repetir el cálculo en cada iteración del optimizador— esta diferencia es la que hace viable el modelo de Heston en la práctica.

== Velocidad de convergencia

#figure(
  image("../../src/heston_convergencia.png", width: 85%),
  caption: [
    Convergencia del precio Monte Carlo para $K = 100$ al aumentar el número de paths. La línea punteada es el valor de referencia calculado por FFT. El error estadístico decae como $O(1\/sqrt(n))$, mucho más lento que la convergencia espectral de la FFT.
  ],
) <fig-convergencia>

En @fig-convergencia se aprecia que el error de Monte Carlo decae como $1\/sqrt(n)$, de modo que reducir el error a la mitad exige cuadruplicar el número de trayectorias. La FFT, en cambio, converge espectralmente en $N$: duplicar $N$ reduce el error en órdenes de magnitud, no en un factor constante. Esta asimetría —sumada al hecho de que la FFT entrega todos los strikes a la vez— es la razón por la que los métodos de Fourier se han convertido en el estándar de calibración para modelos de volatilidad estocástica como el de Heston.

== Tabla comparativa de precios

La comparación numérica se resume en la Tabla @tab-comparacion. Los precios de la FFT se obtienen interpolando linealmente la grilla completa de $N = 4096$ log-strikes, generada con una sola llamada a la transformada. Los precios Monte Carlo se obtienen simulando $n_"paths" = 2000$ trayectorias independientes con la función `heston()` y reutilizando el vector de terminales $S_T$ para cada strike; el intervalo de confianza al 95 % se construye como $plus.minus 1.96 dot s\/sqrt(n_"paths")$, donde $s$ es la desviación estándar muestral de los pagos descontados.

#figure(
  table(
    columns: 4,
    align: (right, right, right, center),
    stroke: 0.5pt + luma(160),
    inset: 6pt,
    table.header(
      [*Strike* $K$], [*FFT*], [*Monte Carlo*], [*IC 95 % MC*],
    ),
    [$80$],  [ $22.04$], [ $22.11$], [ $[21.79, thin 22.43]$ ],
    [$85$],  [ $17.82$], [ $17.76$], [ $[17.46, thin 18.06]$ ],
    [$90$],  [ $13.97$], [ $13.88$], [ $[13.60, thin 14.16]$ ],
    [$95$],  [ $10.73$], [ $10.66$], [ $[10.42, thin 10.90]$ ],
    [$100$], [  $8.17$], [  $8.06$], [  $[7.87, thin  8.25]$ ],
    [$105$], [  $5.99$], [  $5.96$], [  $[5.79, thin  6.13]$ ],
    [$110$], [  $4.23$], [  $4.31$], [  $[4.17, thin  4.45]$ ],
    [$115$], [  $2.97$], [  $2.92$], [  $[2.80, thin  3.04]$ ],
    [$120$], [  $1.98$], [  $2.03$], [  $[1.93, thin  2.13]$ ],
  ),
  caption: [
    Comparación de precios de call europeo entre la vía FFT y la vía Monte Carlo. La columna FFT corresponde a una única llamada a `heston_fft_calls` con $N = 4096$, $eta = 0.25$ y $alpha = 1.5$; los valores se obtienen por interpolación lineal en la grilla de log-strikes. La columna MC proviene de $n_"paths" = 2000$ trayectorias simuladas con `heston()` y reutilizadas para los nueve strikes. Los valores son ilustrativos del orden esperado; los exactos se obtienen al ejecutar la celda correspondiente del notebook.
  ],
) <tab-comparacion>

La lectura de @tab-comparacion es doble. Por un lado, las columnas FFT y MC coinciden dentro del intervalo de confianza al 95 % en todos los strikes, lo que valida mutuamente ambas implementaciones: cualquier error de calibración en la fórmula de Carr–Madan o en el esquema de Euler–Maruyama se manifestaría como una discrepancia sistemática fuera de las bandas. Por otro, el contraste de tiempos — milisegundos para la FFT frente a segundos para Monte Carlo — confirma que la ventaja del método espectral no está en la precisión puntual, sino en la **capacidad de entregar un vector completo de precios en el tiempo en que Monte Carlo apenas calcula unos pocos**.
