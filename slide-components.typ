// Shared visual components for theory decks.
#let lead(body) = text(fill: rgb("#eb811b"), weight: "bold", body)
#let caption(body) = align(center, text(size: 0.67em, fill: rgb("#53666a"), body))
#let pair(left, right) = grid(columns: (1fr, 1fr), gutter: 1cm, align: top, left, right)
#let card(title, body) = block(width: 100%, inset: 12pt, radius: 6pt, fill: rgb("#edf3f4"))[
  #lead(title)
  #v(0.3em)
  #body
]
#let code(body) = block(width: 100%, inset: 12pt, radius: 5pt, fill: rgb("#edf3f4"))[
  #set text(size: 0.9em)
  #body
]

// Authored drawings and experimental plots share the same sizing rules.
#let artwork(folder, name, alt, width: 100%, height: auto) = align(center,
  image("images/" + folder + "/" + name + ".svg",
    width: width, height: height, fit: "contain", alt: alt),
)

// The photographer links to the original file. Keep the licence with the photo.
#let commons-photo(file, alt, page, author, height: 6cm, share-alike: false) = [
  #align(center, image("images/" + file + ".jpg",
    width: 100%, height: height, fit: "contain", alt: alt))
  #v(0.1em)
  #caption[
    #link("https://commons.wikimedia.org/wiki/File:" + page, author) / Wikimedia Commons,
    #if share-alike {
      link("https://creativecommons.org/licenses/by-sa/4.0/")[CC BY-SA 4.0]
    } else {
      link("https://creativecommons.org/licenses/by/2.0/")[CC BY 2.0]
    }
  ]
]
