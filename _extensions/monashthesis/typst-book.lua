function Pandoc(doc)
  local number_depth = tonumber(pandoc.utils.stringify(doc.meta["number-depth"] or ""))
  local number_sections = doc.meta["section-numbering"] ~= nil
  local filter = quarto.utils.file_metadata_filter()
  filter.traverse = "topdown"
  filter.Header = function(heading)
    local metadata = quarto.doc.file_metadata()
    local file = metadata and metadata.file
    if number_sections and heading.level == 1 and file and file.bookItemType == "appendix" then
      return { heading, pandoc.RawBlock("typst", "#show: monash-appendices") }
    end
    if number_depth and heading.level > number_depth and not heading.classes:includes("unnumbered") then
      heading.classes:insert("unnumbered")
      return heading
    end
  end
  return doc:walk(filter)
end
