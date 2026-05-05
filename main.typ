#import "@preview/unify:0.7.1": num, qty
#import "@preview/i-figured:0.2.4"

#set document(
  title: "morris_jeffrey_4446_ProjectReport",
  author: "Jeffrey Morris",
  date: auto,
)

#set text(lang: "en", font: "Liberation Serif")

#set page(
  paper: "us-letter",
  margin: (top: 1in, right: 1in, bottom: 1in, left: 1in),

  footer: context {
    grid(
      columns: (1fr, auto),
      align: (left, right),
      [Jeffrey Morris], counter(page).display(),
    )
  },
)

#show figure.where(kind: table): set figure.caption(position: top)

#set figure(numbering: "1")

#let labeled-counter = counter("labeled-eq")
#let should-number = state("should-number-eq", (:))
#show math.equation: it => {
  if it.has("label") {
    let eq-number = counter(math.equation).get().first()
    let number = labeled-counter.get().first()

    should-number.update(numbered => {
      // Associate this equation number with a new labeled-only number
      numbered.insert(str(eq-number), number + 1)
      numbered
    })
    labeled-counter.step()
  }
  it
}

#set math.equation(numbering: n => {
  let num = should-number.final().at(str(n), default: none)
  if num != none {
    numbering("(1)", num)
  }
})

#set heading(numbering: "I.")
#show heading: it => {
  set align(center)
  set text(size: 12pt)
  block(sticky: true, it)
}
#show heading.where(level: 2): it => {
  set align(left)
  set text(size: 12pt, style: "italic", weight: "semibold")
  block(sticky: true, it)
}



#include "results.typ"
#pagebreak(weak: true)
#include "project-overview.typ"
#pagebreak(weak: true)
#include "design-optimization.typ"
#pagebreak(weak: true)
#include "simulation-data.typ"
#pagebreak(weak: true)
#include "future-work.typ"
#pagebreak(weak: true)
#include "appendix.typ"
#pagebreak(weak: true)
#bibliography("refs.bib", style:"ieee", title: "References")