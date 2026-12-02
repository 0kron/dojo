#import "../lib/conf.typ": conf
#import "../lib/templates.typ": *

// Initial Config
#let name = "Valuación de opciones bajo Heston con FFT"
#let sname = "Proyecto final de Seminario VII"
#let authors = (
    (
      name: "Ain Bolaños Cortés",
      affiliation: "Universidad Panamericana", 
      email: "0267980@up.edu.mx",
    ),
)
#let abstract = []

// Set functions
#set document(
  date: auto,
  title: [#name],
)

#set math.equation(
  numbering: "(1.1)", 
  supplement: "E.",
)

#show ref: it => {
  let eq = math.equation
  let el = it.element
  // Skip all other references.
  if el == none or el.func() != eq { return it }
  // Override equation references.
  link(el.location(), counter(eq).display(at: el.location()))
}

#show: conf.with(
  title: [#name],
  subtitle: [#sname],
  authors: authors,
  abstract: abstract,
)

#show: counter_conf

#include "./sections/01-chp.typ"
#include "./sections/02-chp.typ"
#include "./sections/03-chp.typ"
#include "./sections/04-chp.typ"
#include "./sections/appendix.typ"

#pagebreak()
#heading(numbering: none, outlined: false)[Referencias]
#linebreak()
#bibliography(
  "./refs.bib",
  title: none,
)
