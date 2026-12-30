#import "@preview/touying:0.7.4": *
#import themes.metropolis: *
#import "../utils.typ": author_list, first_author

// Shared by the lecture decks, the course presentation and the GenAI policy.
// The same records drive the cover and the team slide.
#let course-team = (
  (name: "Matteo Magnini", role: "Lecturer", email: "matteo.magnini@uni.lu",
   photo: "matteo_magnini.jpeg", profile: "https://matteomagnini.github.io/"),
  (name: "Souvick Das", role: "Teaching assistant", email: "souvick.das@uni.lu",
   photo: "souvick_das.jpeg", profile: "https://www.uni.lu/fstm-en/people/souvick-das/"),
  (name: "Davide Liga", role: "Teaching assistant", email: "davide.liga@uni.lu",
   photo: "davide_liga.jpeg", profile: "https://daviligade.github.io/"),
)

#let teaching-team = grid(
  columns: (1fr, 1fr, 1fr), gutter: 1.1em, align: center + top,
  ..course-team.map(person => [
    #link(person.profile, image("../images/" + person.photo, width: 100%, alt: person.name))
    #v(0.5em)
    #link(person.profile, strong(person.name))

    #person.role

    #text(size: 0.8em, link("mailto:" + person.email, person.email))
  ]),
)

#let embodied-theme(subtitle, body, duration: 90) = {
  show: metropolis-theme.with(
    aspect-ratio: "16-9",
    footer: self => self.info.institution,
    config-common(
      preamble: pdfpc.config(duration-minutes: duration, last-minutes: 5, note-font-size: 12),
      show-bibliography-as-footnote: bibliography(title: none, "../bibliography.bib"),
    ),
    config-info(
      title: [Intelligent Systems 2],
      subtitle: subtitle,
      author: author_list(course-team.map(person => (
        if person.role == "Lecturer" { first_author(person.name) } else { person.name },
        person.email, person.role,
      )), logo: "images/logo_unilu_fr.svg", width: 19%),
      date: [Summer Semester 2026/2027],
      institution: [University of Luxembourg],
      logo: context {
        if utils.slide-counter.get().first() > 1 {
          align(right, image("../images/logo_unilu_short.svg", height: 1cm))
        }
      },
    ),
  )
  set text(font: "Fira Sans", weight: "light", size: 20pt)
  set par(leading: 0.65em)
  show footnote.entry: set text(size: 0.65em)
  body
}

#let lesson-table(columns, ..cells) = {
  set text(size: 0.86em)
  table(
    columns: columns,
    align: (x, _) => if x == 0 { left } else { center },
    inset: (x: 9pt, y: 7pt),
    fill: (_, y) => if y == 0 { rgb("#edf3f4") } else { none },
    stroke: (x: none, y: 0.7pt + rgb("#d1dcde")),
    ..cells,
  )
}
