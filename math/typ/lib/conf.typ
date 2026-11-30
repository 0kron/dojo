#let conf(
  title: [],
  subtitle: [],
  authors: (), 
  abstract: [],
  doc,
) = {
  // Set rules -----------------------
  set page(
    paper: "a4",
    header: align(
      right,
      title
    ),
    // margin: (x:1.8cm, y: 1.5cm),
    numbering: "1",
  )
  set heading(
    numbering: "1.",
    // (..numbers) => {
    //   let level = numbers.pos().len()
    //   if (level == 1) {
    //     return none
    //   } else {
    //     return numbering("1.", numbers.pos().at(level -1))
    //   }
    // },

    supplement: "Sección",
  )
  set text(
    font: "New Computer Modern",
    size: 11pt,
  )
  set par(justify: true)
  // ---------------------------------
  place(
    center+horizon,
    float: false,
    //scope: "parent",
    {
      align(horizon+center)[
        #text(size: 30pt)[*#title*] \ 
        \
        #text(size: 18pt)[#subtitle] \
        \
      ]

      let count = authors.len()
      let ncols = calc.min(count, 3)
      grid(
        columns: (1fr,) * ncols,
        row-gutter: 24pt,
        ..authors.map(author => [
          #author.name \
          #author.affiliation \
          #link("mailto:" + author.email)
        ]),
      )
    }
  )
  pagebreak()
  outline(depth: 3, title: [Contenido])
  pagebreak()

  doc
}
