= Introducción a la transformada rápida de Fourier (FFT)<intro-fft>
#v(1fr)

- En Heston (@hvalue, @hvolatility), evaluar $P_1$ y $P_2$ directamente presenta dos problemas @carrmadan:
  1. Alto costo: dos integrales por cada precio de ejercicio $K$.
  2. Complicaciones numéricas en las discontinuidades de los _payoffs_ (@condicion-square-integrable).
- *Solución (FFT)* @brunton: dada la función característica $f_j$, calcula un vector completo de precios $K$ pasando de $O(n^2)$ a $O(n log n)$.

#v(1fr)
#pagebreak()

== Series de Fourier
#v(1fr)

Para $f in L^2([-pi, pi])$ periódica y suave por partes @brunton:

$ f(x) = a_0 / 2 + sum_(n=1)^infinity [a_n cos(n x) + b_n sin(n x)] $<fourier-series>

En forma compleja ($f$ con valores en $CC$, base $psi_n(x) = e^(i n x)$):

$ f(x) = sum_(n=-infinity)^infinity c_n e^(i n x), quad c_n = 1/(2 pi) integral_0^(2 pi) f(x) e^(-i n x) dif x $<fourier-complex>

#v(1fr)
#pagebreak()

== Transformada de Fourier
#v(1fr)

Al extender el dominio $[-L, L)$ con $L -> infinity$ ($omega_n = n pi \/ L$) @brunton:

*Transformada de Fourier:*

$ hat(f)(omega) = cal(F)(f(x)) = integral_(-infinity)^infinity f(x) e^(-i omega x) dif x $<fourier-transform>

*Transformada inversa:*

$ f(x) = cal(F)^(-1)(hat(f)(omega)) = 1/(2 pi) integral_(-infinity)^infinity hat(f)(omega) e^(i omega x) dif omega $<fourier-inverse>

#v(1fr)
#pagebreak()

== Transformada discreta de Fourier<dft-intro>
#v(1fr)

Para un vector discreto $bold(f) = [f_1, f_2, dots, f_n]$:

$ hat(f)_k = sum_(j=0)^(n-1) f_j e^(-i 2 pi j k \/ n), quad k = 0, dots, n - 1 $<dft>

$ f_k = 1/n sum_(j=0)^(n-1) hat(f)_j e^(i 2 pi j k \/ n) $<idft>

Equivalente al producto matricial $bold(hat(f)) = F_n bold(f)$ con $omega_n = e^(-i 2 pi \/ n)$: complejidad $O(n^2)$.

#v(1fr)
#pagebreak()

== Algoritmo de la FFT<alg-fft>
#v(1fr)

*Cooley-Tukey* ($n = 2^k$, $k in NN$) @brunton: divide recursivamente la DFT en índices pares e impares:

$ bold(hat(f)) = F_n bold(f) =
mat(delim: "[",
  I_(n/2), -D_(n/2);
  I_(n/2), -D_(n/2);
)
mat(delim: "[",
  F_(n/2), 0;
  0, F_(n/2);
)
mat(delim: "[",
  f_"pares";
  f_"impares";
) $

- $log_2 n$ reducciones con a lo más $n$ multiplicaciones por nivel $==> O(n log n)$.

#v(1fr)
#pagebreak()

#v(1fr)
#figure(
  block(
    width: 100%,
    stroke: 1pt + luma(120),
    inset: 8pt,
    clip: true,
    [
      #set text(size: 8pt)
      #align(left, raw(
        read("../../src/fft.py"),
        lang: "python",
        block: true,
      ))
    ],
  ),
  caption: [
    Implementación recursiva de la FFT y su inversa.
  ],
  supplement: "Código",
)<fft-code>
#v(1fr)
#pagebreak()
