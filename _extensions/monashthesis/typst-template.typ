#let appendix-mode = state("monash-appendix-mode", false)

#let monash-main-matter(body) = {
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1")
  body
}

#let monash-appendices(body) = {
  appendix-mode.update(true)
  counter(heading).update(0)
  set heading(numbering: "A.1")
  body
}

#let chapter-numbering(n) = {
  let chapter = counter(heading).get().first()
  if chapter == 0 {
    str(n)
  } else {
    let pattern = if appendix-mode.get() { "A.1" } else { "1.1" }
    numbering(pattern, chapter, n)
  }
}

#let equation-numbering(n) = "(" + chapter-numbering(n) + ")"

#let chapter-opening-page() = {
  let current-page = here().page()
  query(<monash-chapter-opening>).any(marker => marker.location().page() == current-page)
}

#let chapter-opening(it) = {
  pagebreak(weak: true)
  block(width: 100%, below: 49pt, sticky: true)[
    #metadata(none) <monash-chapter-opening>
    #v(if it.numbering == none { 86pt } else { 98pt })
    #if it.numbering != none [
      #context {
        let location = it.location()
        let prefix = if appendix-mode.at(location) { "Appendix" } else { "Chapter" }
        let number = numbering(it.numbering, ..counter(heading).at(location))
        text(size: 21pt, weight: "bold")[#prefix #number]
      }
      #v(36pt)
    ]
    #text(size: 25pt, weight: "bold", it.body)
  ]
}

#let monash-thesis(
  title: none,
  subtitle: none,
  authors: (),
  degrees: none,
  degree-type: none,
  submitted: none,
  affiliation: none,
  section-numbering: none,
  toc: false,
  toc-title: auto,
  toc-depth: 2,
  doc,
) = {
  let author = authors.join([, ], last: [ and ])
  set document(title: title, author: authors.map(content-to-string))
  set text(font: "Libertinus Serif", size: 11pt, lang: "en", region: "AU")
  set par(justify: true, leading: 0.85em)

  set page(numbering: none)
  align(center)[
    #v(0.4cm)
    #image("figures/monash-bw-logo.jpg", width: 10cm, alt: "Monash University")
    #v(4cm)
    #text(size: 24pt, weight: "bold", title)
    #if subtitle != none {
      parbreak()
      text(size: 16pt, subtitle)
    }
    #v(2cm)
    #text(size: 18pt, author)
    #if degrees != none {
      v(0.2cm)
      text(size: 13pt, degrees)
    }
    #v(1fr)
    #set text(size: 12pt)
    #if degree-type != none [
      A thesis submitted for the degree of #linebreak()
      #degree-type #linebreak()
    ]
    at Monash University in #if submitted == none { datetime.today().year() } else { submitted }
    #if affiliation != none {
      linebreak()
      affiliation
    }
  ]
  pagebreak()
  pagebreak()

  set page(numbering: "i", number-align: center + bottom)
  set heading(numbering: section-numbering)
  set figure(numbering: chapter-numbering)

  if toc {
    show heading.where(level: 1): set text(size: 20pt)
    outline(title: toc-title, depth: toc-depth)
    pagebreak(weak: true)
  }

  show heading.where(level: 1): chapter-opening
  show heading.where(level: 2): set block(above: 1.6em, below: 0.55em)
  set page(
    header-ascent: 21pt,
    footer-descent: 15pt,
    header: context {
      if not chapter-opening-page() {
        block(
          width: 100%,
          inset: (bottom: 3pt),
          stroke: (bottom: 0.4pt),
          text(size: 10pt, title),
        )
      }
    },
    footer: context {
      let page-number = counter(page).display(here().page-numbering())
      if chapter-opening-page() {
        v(7pt)
        align(center, page-number)
      } else {
        block(
          width: 100%,
          inset: (top: 3pt),
          stroke: (top: 0.4pt),
          align(right, text(size: 14pt, weight: "bold", page-number)),
        )
      }
    },
  )
  doc
}
