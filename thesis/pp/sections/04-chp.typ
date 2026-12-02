= Exploración numérica
== Parámetros base y simulación de trayectorias
#v(1fr)

Evaluación de la FFT de Carr-Madan (@cm-fft) frente a Monte Carlo en Heston:

- *Activo y contrato*: $S_0 = 100$, $r = 0.01$, $q = 0$, $T = 1$ ($252$ pasos temporales).
- *Varianza*: $kappa = 1.5$, $theta = 0.04$, $sigma = 0.3$, $rho = -0.7$, $v_0 = 0.04$.
- *Condición de Feller*: $2 kappa theta = 0.12 > sigma^2 = 0.09 ==> v(t) > 0$.

#v(1fr)
#pagebreak()

#v(1fr)
#figure(
  image("../../src/heston_trayectorias.png", width: 85%),
  caption: [Ocho trayectorias simuladas de $S(t)$ ($mu = 0.30$, $EE[S_t] = S_0 e^(mu t)$) y $v(t)$ ($theta = 0.04$) en $252$ pasos.],
  supplement: "Gráfica",
)<fig-trayectorias>
#v(1fr)
#pagebreak()

== Comparación de precios: Monte Carlo frente a FFT
#v(1fr)

Evaluación en $K in {80, 85, dots, 120}$ ($S_0 = 100$, $r = 0.01$, $T = 1$):

- *Monte Carlo*: $2000$ trayectorias terminales $S_T$ ($252$ pasos) $--> 21$ ms.
- *FFT de Carr-Madan*: $N = 4096$, $eta = 0.25$, $alpha = 1.5$ (@alpha-condition).
  - Por @fft-constraint: $Delta k approx 0.0061$, $b approx 12.57$.
  - Entrega los $4096$ _strikes_ en una sola llamada $--> 27.18$ ms.

#v(1fr)
#pagebreak()

#v(1fr)
#figure(
  [
    #set text(size: 13pt)
    #table(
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
    )
  ],
  caption: [Precios _call_ ($T = 1$): Monte Carlo ($2000$ trayectorias) vs. FFT ($N = 4096$, $eta = 0.25$, $alpha = 1.5$).],
  supplement: "Tabla",
)<tab-comparacion>
#v(1fr)
#pagebreak()

#v(1fr)
#figure(
  image("../../src/heston_comparacion.png", width: 85%),
  caption: [Curva FFT vs. estimadores MC con IC 95% (izq.) y diferencia $C_"MC" - C_"FFT"$ (der.).],
  supplement: "Gráfica",
)<fig-comparacion>

- Tiempos similares, pero la FFT calcula $4096$ _strikes_ en $O(N log N)$ (@cm-fft).
- En @tab-comparacion y @fig-comparacion, MC presenta un sesgo muestral positivo ($+0.25$ a $+1.06$) por reutilizar la misma muestra de $S_T$.

#v(1fr)
#pagebreak()

== Velocidad de convergencia
#v(1fr)

Referencia _at-the-money_ ($K = 100$): $C_"ref"(100) = 8.07680429$ (FFT con $N = 32768$, $eta = 0.25$, $alpha = 1.5$).

#figure(
  [
    #set text(size: 14pt)
    #table(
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
    )
  ],
  caption: [Convergencia del estimador de Monte Carlo para $K = 100$ respecto a $C_"ref" = 8.07680429$.],
  supplement: "Tabla",
)<tab-conv-mc>

#v(1fr)
#pagebreak()

#v(1fr)
#figure(
  [
    #set text(size: 14pt)
    #table(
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
    )
  ],
  caption: [Convergencia de la FFT de Carr-Madan ($eta = 0.25$, $alpha = 1.5$) para $K = 100$ respecto a $C_"ref" = 8.07680429$.],
  supplement: "Tabla",
)<tab-conv-fft>

#v(1fr)
#pagebreak()


#v(1fr)
#figure(
  image("../../src/heston_convergencia_comparada.png", width: 80%),
  caption: [Convergencia en $K = 100$ hacia $C_"ref" = 8.07680429$: Monte Carlo vs. FFT.],
  supplement: "Gráfica",
)<fig-convergencia>

- *Monte Carlo* (@tab-conv-mc): error estándar $O(1 \/ sqrt(M))$ con ruido estocástico ($tilde 10^(-1)$ en $M = 25000$).
- *FFT* (@tab-conv-fft, @fig-convergencia): decaimiento monótono y determinista ($1.24 times 10^(-5)$ en $N = 16384$); duplicar $N$ reduce $Delta k$ (@fft-constraint) y extiende $v_N$ (@cm-inversion).

