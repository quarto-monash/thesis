#show: doc => monash-thesis(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
  authors: ($for(by-author)$$if(it.name.literal)$[$it.name.literal$],$endif$$endfor$),
$if(degrees)$
  degrees: [$degrees$],
$endif$
$if(degreetype)$
  degree-type: [$degreetype$],
$endif$
$if(submitted)$
  submitted: [$submitted$],
$endif$
$if(affiliation)$
  affiliation: [$affiliation$],
$endif$
$if(section-numbering)$
  section-numbering: "$section-numbering$",
$endif$
$if(toc)$
  toc: $toc$,
$endif$
$if(toc-title)$
  toc-title: [$toc-title$],
$endif$
  toc-depth: $toc-depth$,
  doc,
)
