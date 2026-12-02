

<!-- README.md is generated from README.qmd. Please edit that file -->

# Monash Thesis Template

This is a Quarto template that assists you in creating a Monash
University thesis.

## Installation

You can create a thesis based on this template with the following
command:

``` bash
quarto use template quarto-monash/thesis
```

This will install the extension and create the files that you can use as
a starting place for your thesis.

## Render the thesis

The default build writes the HTML book and a Typst PDF to `_book/`.

``` bash
quarto render
```

Set `submitted` in `_quarto.yml` to the year that should appear on the
Typst title page.

To build the LaTeX PDF alongside them, use a separate output directory.

``` bash
quarto render --to monashthesis-pdf --output-dir _book-latex
```

[![](examples/template.png)](examples/template.pdf)
