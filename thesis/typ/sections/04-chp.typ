= Exploración numérica
#linebreak()
Con el algoritmo de Carr-Madan formulado en @cm-fft, pasamos a evaluar su desempeño numérico en la valuación de una opción _call_ europea bajo el modelo de Heston. Para contrastar los precios obtenidos con la FFT y medir su precisión, tomamos como referencia comparativa una simulación de Monte Carlo sobre la dinámica del activo y su varianza estocástica.


== Parámetros base y simulación de trayectorias

Fijamos los parámetros del mercado y del modelo de Heston para todos los experimentos numéricos:

- Activo y contrato: 
  - $S_0 = 100$, tasa libre de riesgo $r = 0.01$, tasa de dividendos $q = 0$ y vencimiento $T = 1$.
- Dinámica de la varianza: 
  - Velocidad de reversión a la media $kappa = 1.5$, varianza de largo plazo $theta = 0.04$, volatilidad de la varianza $sigma = 0.3$, correlación $rho = -0.7$ y varianza inicial $v_0 = 0.04$.

Observemos que con estos valores se satisface la condición de Feller, ya que $2 kappa theta = 0.12 > sigma^2 = 0.09$, lo cual garantiza que el proceso de varianza permanezca estrictamente positivo. Para la discretización temporal de las trayectorias se emplean $252$ pasos en el intervalo $[0, T]$, equivalentes a un año bursátil.

Antes de valuar opciones bajo la medida neutral al riesgo, simulamos ocho realizaciones del proceso bajo la medida física con deriva $mu = 0.30$ para inspeccionar el comportamiento del activo y de la varianza. En @fig-trayectorias se muestran dichas trayectorias junto con el valor esperado teórico $EE[S_t] = S_0 e^(mu t)$ para el activo y el nivel de largo plazo $theta = 0.04$ para $v(t)$, alrededor del cual oscila la varianza por efecto de la reversión a la media.

#figure(
  image("../../src/heston_trayectorias.png", width: 100%),
  caption: [Ocho trayectorias simuladas del precio del activo $S(t)$ con $mu = 0.30$ y de su varianza $v(t)$ con $theta = 0.04$ en $252$ pasos.],
  supplement: "Gráfica",
)<fig-trayectorias>


== Comparación de precios: Monte Carlo frente a FFT

Para comparar ambos métodos, evaluamos la opción _call_ europea en nueve precios de ejercicio $K in {80, 85, dots, 120}$ centrados alrededor de $S_0 = 100$.

En el método de Monte Carlo se generan $2000$ trayectorias terminales $S_T$ bajo la medida neutral al riesgo (con deriva $r = 0.01$ y $252$ pasos temporales) una sola vez, y se reutilizan para calcular el precio descontado $e^(-r T) max{S_T - K, 0}$ y su intervalo de confianza al 95% en cada $K$. El cálculo completo toma $0.021$ s ($21$ ms).

Por su parte, la FFT de Carr-Madan se ejecuta en una sola llamada con $N = 4096$, paso de integración $eta = 0.25$ y factor de amortiguamiento $alpha = 1.5$ (compatible con @alpha-condition). De la restricción @fft-constraint se obtiene un espaciamiento en el log-precio de ejercicio de $Delta k = 2 pi \/ (N eta) approx 0.0061$ y $b = pi \/ eta approx 12.57$. En $27.18$ ms el algoritmo entrega simultáneamente los precios para los $4096$ precios de ejercicio de la malla, a partir de los cuales se interpolan los nueve valores de interés.

#figure(
  table(
    columns: 5,
    align: (right, right, center, right, right),
    [*$K$*], [*$C_"MC"$*], [*IC 95% (MC)*], [*$C_"FFT"$*], [*$C_"MC" - C_"FFT"$*],
    [80.0], [23.4447], [$[22.7239, 24.1655]$], [22.3804], [$+1.0643$],
    [85.0], [19.2085], [$[18.5292, 19.8878]$], [18.2617], [$+0.9468$],
    [90.0], [15.3142], [$[14.6881, 15.9403]$], [14.4595], [$+0.8547$],
    [95.0], [11.8165], [$[11.2535, 12.3794]$], [11.0425], [$+0.7740$],
    [100.0], [8.7838], [$[8.2921, 9.2756]$], [8.0777], [$+0.7061$],
    [105.0], [6.2404], [$[5.8243, 6.6565]$], [5.6161], [$+0.6243$],
    [110.0], [4.1881], [$[3.8476, 4.5287]$], [3.6817], [$+0.5065$],
    [115.0], [2.6381], [$[2.3695, 2.9066]$], [2.2629], [$+0.3751$],
    [120.0], [1.5519], [$[1.3476, 1.7562]$], [1.2993], [$+0.2526$],
  ),
  caption: [Comparación de precios de la opción _call_ europea ($T = 1$) obtenidos con Monte Carlo ($2000$ trayectorias) y con la FFT de Carr-Madan ($N = 4096$, $eta = 0.25$, $alpha = 1.5$).],
  supplement: "Tabla", 
)<tab-comparacion>

Los resultados de @tab-comparacion y @fig-comparacion muestran dos aspectos relevantes. Primero, aunque para $2000$ trayectorias los tiempos de ejecución son similares ($21$ ms frente a $27.18$ ms), la FFT calcula la curva completa de $4096$ precios de ejercicio en una sola evaluación, tal como anticipaba el análisis de complejidad $O(N log N)$ de @cm-fft. Segundo, la estimación de Monte Carlo con $2000$ trayectorias exhibe un error muestral positivo sistemático en todos los precios de ejercicio (entre $+0.2526$ y $+1.0643$), debido a que los nueve precios comparten la misma realización de $S_T$; en consecuencia, los valores de la FFT quedan fuera de los intervalos de confianza al 95% construidos con esa muestra.

#figure(
  image("../../src/heston_comparacion.png", width: 100%),
  caption: [Curva de precios de la opción _call_ obtenida por FFT frente a los estimadores de Monte Carlo con intervalos de confianza al 95% (izquierda) y diferencia $C_"MC" - C_"FFT"$ por precio de ejercicio (derecha).],
  supplement: "Gráfica",
)<fig-comparacion>


== Velocidad de convergencia

Para cuantificar la precisión de ambos métodos sin depender de una sola muestra, fijamos el precio de ejercicio _at-the-money_ $K = 100$ y tomamos como valor de referencia el precio calculado mediante la FFT con $N = 32768$ ($eta = 0.25$, $alpha = 1.5$), que arroja $C_"ref" (100) = 8.07680429$.

A continuación, medimos el error absoluto $|C - C_"ref"|$ al incrementar el número de trayectorias $M$ en Monte Carlo (de $100$ a $25000$, con semilla independiente para cada tamaño de muestra) y el número de puntos de frecuencia $N = 2^m$ en la FFT (de $64$ a $16384$, manteniendo fijos $eta = 0.25$ y $alpha = 1.5$).

#figure(
  table(
    columns: 4,
    align: (right, right, right, right),
    [*Trayectorias $M$*], [*$C_"MC"$*], [*$|C_"MC" - C_"ref"|$*], [*Error estándar*],
    [100], [9.265564], [$1.19 times 10^(0)$], [$1.13 times 10^(0)$],
    [250], [7.826275], [$2.51 times 10^(-1)$], [$6.37 times 10^(-1)$],
    [500], [7.192711], [$8.84 times 10^(-1)$], [$4.23 times 10^(-1)$],
    [1000], [8.133974], [$5.72 times 10^(-2)$], [$3.34 times 10^(-1)$],
    [2000], [8.153299], [$7.65 times 10^(-2)$], [$2.41 times 10^(-1)$],
    [5000], [8.355462], [$2.79 times 10^(-1)$], [$1.53 times 10^(-1)$],
    [10000], [8.054492], [$2.23 times 10^(-2)$], [$1.06 times 10^(-1)$],
    [25000], [8.216101], [$1.39 times 10^(-1)$], [$6.76 times 10^(-2)$],
  ),
  caption: [Convergencia del estimador de Monte Carlo para $K = 100$ respecto al valor de referencia $C_"ref" = 8.07680429$.],
  supplement: "Tabla",
)<tab-conv-mc>

#figure(
  table(
    columns: 3,
    align: (right, right, right),
    [*Puntos $N$*], [*$C_"FFT"$*], [*$|C_"FFT" - C_"ref"|$*],
    [64], [10.579984], [$2.50 times 10^(0)$],
    [128], [9.047449], [$9.71 times 10^(-1)$],
    [256], [8.151110], [$7.43 times 10^(-2)$],
    [512], [8.112188], [$3.54 times 10^(-2)$],
    [1024], [8.090873], [$1.41 times 10^(-2)$],
    [2048], [8.079765], [$2.96 times 10^(-3)$],
    [4096], [8.077743], [$9.39 times 10^(-4)$],
    [8192], [8.076842], [$3.73 times 10^(-5)$],
    [16384], [8.076817], [$1.24 times 10^(-5)$],
  ),
  caption: [Convergencia de la FFT de Carr-Madan ($eta = 0.25$, $alpha = 1.5$) para $K = 100$ respecto a $C_"ref" = 8.07680429$.],
  supplement: "Tabla",
)<tab-conv-fft>

El contraste entre @tab-conv-mc y @tab-conv-fft, resumido visualmente en @fig-convergencia, refleja la diferencia estructural entre ambos esquemas:

- En Monte Carlo, el error estándar disminuye a tasa $O(1 \/ sqrt(M))$ (pasa de $1.13$ con $M = 100$ a $0.0676$ con $M = 25000$) y el error puntual oscila alrededor del valor de referencia por el ruido estocástico. Incluso con $25000$ trayectorias, el error absoluto se mantiene en el orden de $10^(-1)$.
- En la FFT, el error decae de manera monótona y determinista al aumentar $N$. Con $N = 256$ el error ya se ubica en $7.43 times 10^(-2)$, con $N = 4096$ desciende por debajo de $10^(-3)$ ($9.39 times 10^(-4)$) y con $N = 16384$ alcanza $1.24 times 10^(-5)$. Al mantener fijo $eta = 0.25$, duplicar $N$ reduce a la mitad el espaciamiento $Delta k$ de @fft-constraint (disminuyendo el error de interpolación en $K = 100$) y al mismo tiempo extiende el extremo superior de integración $v_N = eta (N - 1)$ en @cm-inversion.

#figure(
  image("../../src/heston_convergencia_comparada.png", width: 100%),
  caption: [Convergencia del precio del _call_ en $K = 100$ hacia el valor de referencia $C_"ref" = 8.07680429$ para Monte Carlo (en función del número de trayectorias) y la FFT (en función del número de frecuencias $N$).],
  supplement: "Gráfica",
)<fig-convergencia>

En conjunto, los experimentos confirman las ventajas teóricas expuestas en la sección anterior: la fórmula de Carr-Madan evaluada con la FFT supera ampliamente a la simulación de Monte Carlo en estabilidad y precisión, y entrega simultáneamente toda la superficie de precios de ejercicio a un costo computacional bajo.

#linebreak()
