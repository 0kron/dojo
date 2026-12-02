= Apéndice A: Código Carr-Madan y Monte Carlo

#show figure: set block(breakable: true)

#figure(
  block(
    width: 100%,
    stroke: 1pt + luma(120),
    clip: true,
    raw(
      read("../../src/analisis.py"),
      lang: "python",
      block: true,
    ),
  ),
  caption: [
    Implementaciones de la función característica de Heston, el precio de $C_T$ y la simulación de Heston para el método Monte Carlo.
  ],
  supplement: "Código",
) <fft-code>
#linebreak()

