// Monash thesis: Typst template for Quarto.
//
// Reproduces the LaTeX format of this extension (report class, Charter body,
// Fira Sans headings, 1.5 line spacing, fancyhdr header and footer).
// Lengths below were measured from the LaTeX PDF, so that baselines match.
//
// Most headings and running heads use text whose top and bottom edges are
// both at the baseline. Such a line has zero height, so the spacing set
// around it is the exact distance between baselines.

#let body-font = "XCharter"
#let sans-font = "Fira Sans" // with tabular figures, as FiraSans[lf,t]
#let mono-font = "DejaVu Sans Mono" // the same design as Bera Sans Mono
#let math-font = "XCharter Math"
#let link-color = rgb("#0000ff")

// Charter at 11pt is scaled by 0.96 in LaTeX (mathdesign).
#let body-size = 10.5pt
#let mono-size = 9.2pt

// Vertical rhythm: \setstretch{1.5} gives 20.3pt between baselines, and the
// parskip package adds 6.8pt between paragraphs.
#let baselineskip = 20.3pt
#let parskip = 6.8pt
#let cap-height = 0.671 * body-size // XCharter
#let mono-cap-height = 0.729 * mono-size // DejaVu Sans Mono
#let leading = baselineskip - cap-height
#let par-spacing = leading + parskip

// LaTeX puts the first baseline 13.93pt below the top of the text block;
// Typst puts it one cap height below. The top margin absorbs the difference.
#let first-baseline = 13.93pt

#let on-baseline(body) = text(top-edge: "baseline", bottom-edge: "baseline", body)

// ── Numbering ────────────────────────────────────────────────────────────────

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

// Cross-references: as with hyperref, only the number is a link, and
// equations are referred to without parentheses ("Equation 1.1").
#let cross-reference(it) = {
  let el = it.element
  if el == none or it.supplement == [] {
    return text(fill: link-color, it)
  }
  let supplement = if it.supplement == auto { el.supplement } else if type(it.supplement) == function { (it.supplement)(el) } else { it.supplement }
  let number = if el.func() == math.equation {
    context {
      let location = el.location()
      let chapter = counter(heading).at(location).first()
      let n = counter(math.equation).at(location).first()
      let label = if chapter == 0 { str(n) } else {
        numbering(if appendix-mode.at(location) { "A.1" } else { "1.1" }, chapter, n)
      }
      link(location, text(fill: link-color, label))
    }
  } else {
    ref(it.target, supplement: [])
  }
  [#supplement~#number]
}

// ── Chapter openings ─────────────────────────────────────────────────────────

#let chapter-opening-page() = {
  let current-page = here().page()
  query(<monash-chapter-opening>).any(marker => marker.location().page() == current-page)
}

// A chapter title on a new page, set in the style of \chapter in report.cls.
// `top` is the distance from the top of the text block to the first baseline.
#let chapter-block(top: 0pt, below: 0pt, body) = {
  pagebreak(weak: true)
  block(width: 100%, below: below, sticky: true)[
    #metadata(none) <monash-chapter-opening>
    #set par(justify: false, leading: 1.8em, spacing: 0pt)
    #set text(font: sans-font, number-width: "tabular", weight: "bold")
    #v(top)
    #on-baseline(body)
  ]
}

#let chapter-opening(it) = {
  let title = text(size: 24.88pt, it.body)
  if it.numbering == none {
    chapter-block(top: 108.45pt, below: 59pt - cap-height, title)
  } else {
    chapter-block(top: 101.05pt, below: 58.9pt - cap-height)[
      #context {
        let location = it.location()
        let prefix = if appendix-mode.at(location) { "Appendix" } else { "Chapter" }
        let number = numbering(it.numbering, ..counter(heading).at(location))
        text(size: 20.74pt)[#prefix #number]
      }
      #v(81.5pt)
      #title
    ]
  }
}

// ── Section headings (titlesec: compact, sf, bf) ────────────────────────────

// `top` places the baseline when the heading starts a page; `above` is the
// rest of the distance from the previous baseline; `below` is the space to
// the top of what follows. Typst uses the larger of two adjacent block
// spacings, so the block keeps a paragraph space below it and pulls itself
// up instead; quotes and code then follow a heading as closely as text does.
#let section-heading(it, size: 10.95pt, top: 0pt, above: 0pt, below: 0pt) = block(
  width: 100%,
  above: above,
  below: par-spacing,
  sticky: true,
)[
  #set par(justify: false, leading: 1.8em)
  #set text(font: sans-font, number-width: "tabular", size: size, weight: "bold")
  #v(top)
  #on-baseline({
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
  })
  #v(below - par-spacing)
]

// ── Code blocks ──────────────────────────────────────────────────────────────

// Replaces Quarto's definition: a full-width shaded box with square corners
// that extends slightly into the margins, as \Shaded does in LaTeX.
#let Skylighting(fill: none, number: false, start: 1, sourcelines) = {
  let blocks = []
  let lnum = start - 1
  for ln in sourcelines {
    if number {
      lnum = lnum + 1
      blocks = blocks + box(width: if start + sourcelines.len() > 999 { 30pt } else { 24pt }, text(fill: rgb("#aaaaaa"), [ #lnum ]))
    }
    blocks = blocks + ln + EndLine()
  }
  // Quarto wraps this in a block, which sits one paragraph space below the
  // preceding text; the shading starts 14.4pt below that text's baseline.
  set par(justify: false, leading: baselineskip - mono-cap-height)
  v(14.4pt - par-spacing)
  block(
    fill: rgb("#f1f3f5"),
    width: 100%,
    outset: (x: 4.3pt),
    inset: (top: 11.1pt - mono-cap-height, bottom: 5.4pt),
    blocks,
  )
}

// ── Table of contents ────────────────────────────────────────────────────────

#let toc-entry(it) = {
  let number = it.prefix()
  let target = it.element.location()
  if it.level == 1 {
    block(above: 24.7pt - cap-height, below: 0pt, {
      set text(weight: "bold")
      link(target, text(fill: link-color, {
        if number != none { box(width: 15.7pt, number) }
        it.body()
      }))
      h(1fr)
      it.page()
    })
  } else {
    let indent = 15.7pt + (it.level - 2) * 23.7pt
    let number-width = 23.7pt + (it.level - 2) * 8.8pt
    block(above: 14.25pt - cap-height, below: 0pt, pad(left: indent, {
      link(target, text(fill: link-color, {
        if number != none { box(width: number-width, number) }
        it.body()
      }))
      h(0.5em)
      box(width: 1fr, repeat(gap: 4.6pt)[.])
      box(width: 25.4pt, align(right, it.page()))
    }))
  }
}

#let table-of-contents(title: none, depth: 2) = {
  chapter-block(top: 95.05pt, below: 0pt, text(size: 24.88pt, title))
  v(65.4pt - 24.7pt) // the first entry adds its own space above
  set par(leading: 14.25pt - cap-height)
  show outline.entry: toc-entry
  outline(title: none, depth: depth)
  pagebreak(weak: true)
}

// ── Captions ─────────────────────────────────────────────────────────────────

// Bold label and italic text, centred when it fits on one line and with a
// hanging indent otherwise (caption package: format=hang).
#let caption(it) = context {
  let label = strong[#it.supplement #it.counter.display(it.numbering):]
  let body = emph(it.body)
  layout(size => {
    let one-line = [#label #body]
    if measure(one-line).width <= size.width {
      align(center, one-line)
    } else {
      grid(columns: (auto, 1fr), column-gutter: 0.3em, label, align(left, body))
    }
  })
}

// ── Main template ────────────────────────────────────────────────────────────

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

  set page(
    paper: "a4",
    margin: (x: 2.5cm, top: 2.5cm + first-baseline - cap-height, bottom: 2.5cm),
    header-ascent: 0pt,
    footer-descent: 0pt,
  )
  set text(font: body-font, size: body-size, lang: "en", region: "AU")
  set par(justify: true, leading: leading, spacing: par-spacing)
  show math.equation: set text(font: math-font)
  show raw: set text(font: mono-font, size: mono-size)
  show link: set text(fill: link-color)
  show ref: cross-reference
  show math.equation.where(block: true): set block(above: par-spacing + 8.8pt, below: par-spacing + 6.3pt)

  // Block quotes are indented on both sides (2.5em, then 2.2em when nested).
  show quote.where(block: true): it => block(above: par-spacing, below: par-spacing, {
    show quote.where(block: true): inner => block(
      above: par-spacing,
      below: par-spacing,
      pad(x: 24.1pt, inner.body),
    )
    pad(x: 27.4pt, it.body)
  })

  // Figures and tables.
  show figure.caption: caption
  show figure: set block(above: 10.3pt, below: 20pt)
  show figure: set figure(gap: 15.4pt - cap-height)
  show figure.where(kind: "quarto-float-tbl"): set block(above: 28.6pt - cap-height, below: 39.5pt - cap-height)
  show figure.where(kind: "quarto-float-tbl"): set figure(gap: 14.5pt)

  // booktabs: heavy rules above and below, a light rule under the header.
  set table(
    stroke: none,
    inset: (_, y) => (
      x: 6pt,
      top: if y == 0 { 10.65pt } else if y == 1 { 10.55pt } else { 6.6pt },
      bottom: if y == 0 { 8.2pt } else { 6.65pt },
    ),
  )
  set table.hline(stroke: 0.55pt)
  show table: it => box(stroke: (top: 0.88pt, bottom: 0.88pt), inset: (bottom: 1.75pt), it)

  // Bibliography: hanging indent, no extra space between entries.
  show <refs>: set par(hanging-indent: 1em, spacing: leading, justify: true)
  show <refs>: it => {
    show link: set text(font: mono-font, size: mono-size)
    it
  }

  // ── Title page ─────────────────────────────────────────────────────────────
  page(numbering: none, header: none, footer: none, {
    set align(center)
    set block(spacing: 0pt)
    set text(font: sans-font, number-width: "tabular")
    set par(justify: false, spacing: 0pt)
    show: on-baseline
    v(97.15pt - 2.5cm - first-baseline + cap-height)
    image("figures/monash-bw-logo.jpg", width: 10cm, alt: "Monash University")
    v(149.4pt)
    block(text(size: 24pt, weight: "bold", par(leading: 28pt, title)))
    if subtitle != none {
      v(24pt)
      block(text(size: 16pt, par(leading: 20pt, subtitle)))
    }
    v(77.6pt)
    block(text(size: 18pt, par(leading: 20pt, author)))
    if degrees != none {
      v(21.4pt)
      block(text(size: 13pt, par(leading: 15pt, degrees)))
    }
    v(1fr)
    set text(size: 12pt)
    set par(leading: 15.7pt)
    if degree-type != none [
      A thesis submitted for the degree of \
      #degree-type \
    ]
    [at Monash University in #if submitted == none { datetime.today().year() } else { submitted }]
    if affiliation != none {
      linebreak()
      affiliation
    }
  })
  // The back of the title page is blank.
  page(numbering: none, header: none, footer: none, [])

  // ── Running heads ──────────────────────────────────────────────────────────
  // Chapter openings: centred page number. Other pages: title over a rule,
  // and a rule over a large bold page number at the right.
  // Header positions are measured from the top of the page, footer positions
  // from the bottom of the text block.
  let text-bottom = 297mm - 2.5cm
  set page(
    numbering: "i",
    header: context {
      if not chapter-opening-page() {
        set text(font: sans-font, number-width: "tabular", size: 10.95pt)
        place(top + left, dy: 44.9pt, on-baseline(title))
        place(top + left, dy: 49.1pt, line(length: 100%, stroke: 0.4pt))
      }
    },
    footer: context {
      set text(font: sans-font, number-width: "tabular")
      let page-number = counter(page).display(here().page-numbering())
      if chapter-opening-page() {
        place(top + center, dy: 803.9pt - text-bottom, on-baseline(text(size: 10.95pt, page-number)))
      } else {
        place(top + left, dy: 787.1pt - text-bottom, line(length: 100%, stroke: 0.4pt))
        place(top + right, dy: 806.7pt - text-bottom, on-baseline(text(size: 14.4pt, weight: "bold", page-number)))
      }
    },
  )

  set heading(numbering: section-numbering)
  set figure(numbering: chapter-numbering)

  if toc {
    table-of-contents(title: toc-title, depth: toc-depth)
  }

  // Later rules take precedence, so the catch-all for levels 4+ comes first.
  show heading: it => section-heading(it, size: 10.95pt, top: cap-height, above: 25.4pt - cap-height, below: 20.8pt - cap-height)
  show heading.where(level: 3): it => section-heading(it, size: 12pt, top: 10.75pt, above: 20.25pt, below: 21.35pt - cap-height)
  show heading.where(level: 2): it => section-heading(it, size: 14.4pt, top: 14.95pt, above: 37.15pt, below: 25.35pt - cap-height)
  show heading.where(level: 1): chapter-opening
  doc
}
