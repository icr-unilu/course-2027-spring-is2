#import "@preview/touying:0.7.4": *
#import themes.metropolis: *
#import "utils.typ": *
#import "slide-components.typ": lead, caption
#import "@preview/fontawesome:0.6.0": *

// Course introduction, approximately 30 minutes within the first 90-minute lecture.
// Timetable, rooms and project deadlines will be announced on Moodle.
#let pdfpc-config = pdfpc.config(
  duration-minutes: 30,
  last-minutes: 5,
  note-font-size: 12,
  disable-markdown: false,
)

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: self => self.info.institution,
  config-common(preamble: pdfpc-config),
  config-info(
    title: [Intelligent Systems 2],
    subtitle: [Course presentation],
    author: author_list(
      (
        (first_author("Matteo Magnini"), "matteo.magnini@uni.lu"),
        ("Souvick Das", "souvick.das@uni.lu"),
      ),
      logo: "images/logo_unilu_fr.svg",
      width: 20%,
    ),
    date: [Summer Semester 2026/2027],
    institution: [University of Luxembourg],
    logo: context {
      if utils.slide-counter.get().first() > 1 {
        align(right, image("images/logo_unilu_short.svg", height: 1cm))
      }
    },
  ),
)

#set text(font: "Fira Sans", weight: "light", size: 20pt)
#set par(leading: 0.65em)
#show footnote.entry: set text(size: 0.7em)


#title-slide()

= About the course

== Teachers

#grid(
  columns: 2,
  gutter: 1.5cm,

  [
    #box(
      inset: (x: 0.8em, y: 0.8em),
      radius: 0.6em,
      height: 6cm,
      [
        #align(center)[
          #image("images/matteo_magnini.jpeg", height: 100%)

          #v(0.6em)
          // Stile simile al first_author sulla title slide
          #first_author("Matteo Magnini")

          #v(0.3em)
          Postdoctoral Researcher

          #v(0.2em)
          #fa-icon("github")
          matteomagnini.github.io
        ]
      ],
    )
  ],

  [
    #box(
      inset: (x: 0.8em, y: 0.8em),
      radius: 0.6em,
      height: 6cm,
      [
        //Remove the vertical space below if the link is on one line.
        //#v(1.2em)
        #align(center)[
          #image("images/souvick_das.jpeg", height: 100%)

          #v(0.6em)
          Souvick Das

          #v(0.3em)
          Postdoctoral Researcher

          #v(0.2em)
          #fa-icon("user-graduate")
          www.uni.lu/fstm-en/people/souvick-das
        ]
      ],
    )
  ],
)

== A New Edition of IS2

// Keep the Imgflip frame at its native aspect ratio and typeset the new subtitle.
#align(center)[
  #link("https://imgflip.com/memegenerator/340530732/The-republic-will-be-reorganized")[
    #block(width: 19cm, height: 19cm * 361 / 844, clip: true)[
      #place(top + left, image("images/overview/palpatine-senate.png", width: 100%,
        alt: "Palpatine addressing the Galactic Senate"))
      #place(bottom + center, block(width: 100%, height: 19cm * 78 / 844,
        fill: black, align(center + horizon, text(fill: white, size: 23pt, weight: "bold")[
          The course will be reorganized
        ])))
    ]
  ]
]
#align(center)[…and by imperial decree, every simulation shall record its seed.]

== Time schedule

#lead[A lecture and a practical session most weeks]

- *Theory* with Matteo Magnini and *practice* with Souvick Das. Each component has 14 sessions of 90 minutes.
- *Workload:* 21 contact hours per teacher, 42 overall, for 4 ECTS.
- *Moodle* will carry the timetable, rooms and any changes to the weekly pattern.

== Where to find the material

#lead[Use Moodle for deadlines and GitHub for the material]

- *Moodle: official channel* \
  Timetable, rooms, announcements, exercise instructions and assessment submissions. The course link will be announced.

- *GitHub page* \
  Course overview and presentation: \
  #link("https://icr-unilu.github.io/course-2027-spring-is2")[icr-unilu.github.io/course-2027-spring-is2]

- *GitHub releases: PDF slides* \
  Published slide decks are available in the latest release: \
  #link("https://github.com/icr-unilu/course-2027-spring-is2/releases/latest")[github.com/icr-unilu/course-2027-spring-is2/releases/latest]

== Assessment

#grid(columns: (1fr, 1fr), gutter: 1.4cm,
  [
    #lead[50% · Written examination]

    Individual, *closed book*. \
    Bring only a _pen and calculator_.

    Questions cover both theory and practice.
    The exam is designed to be completed in _90 minutes_.

    We assess correctness, completeness and clear reasoning.
  ],
  [
    #lead[50% · Project and written report]

    Individual or groups of *at most three*.

    Submit source code, reproduction instructions, results and a report identifying _each member's contribution_.

    We assess design, implementation, methodology, reproducibility and critical analysis.
  ],
)

== Repeating students

#grid(columns: (1fr, 1fr), gutter: 1.4cm,
  [
    #lead[2026/2027 · The reformed course]

    Students from the previous version of the course must *re-enrol and repeat the full course*:

    - New project and report: *50%*.

    - New written examination: *50%*.

    - Previous marks do not carry over.
  ],
  [
    #lead[From 2027/2028]

    If Matteo Magnini continues as coordinator, the previous year's project can carry forward:
    - Sufficient project: at least 10/20, repeat only the written examination.
    - Insufficient project: repeat both assessments.

    *50% retained project + 50% new exam.*
  ],
)

== Use of generative artificial intelligence

#lead[Transparent assistance with human intellectual responsibility]

- Include a *mandatory disclosure*: tools, purposes, and affected material.
- Retain control over specifications, design choices, verification and conclusions.
  - _No autopilot nor cognitive surrender!_
- Generate code-derived artefacts from _reproducible sources_.
- _Verify references_ against the original publications.

#v(0.5em)
The separate *GenAI use policy* deck provides detailed rules, examples and a disclosure template.
Here you can find more about it:\
- #fa-icon("file-pdf") #link("https://icr-unilu.github.io/course-2027-spring-is2/releases/latest/download/genai-use-policy.pdf")[genai-use-policy.pdf].


== Course overview


#{
  set text(size: 16pt)

  table(
    columns: (1fr, 1fr),
    inset: (x: 10pt, y: 9pt),
    stroke: 0.5pt + rgb("d8dfe1"),
    align: left + top,
    fill: (x, y) => if y == 0 {
      rgb("e5ecee")
    } else {
      none
    },

    table.header(
      [*Theory*],
      [*Practice*],
    ),

    [
      _Foundations_

      Intelligence, agency and autonomy.
      Knowledge representation, reasoning,
      navigation and planning.
    ],
    [
      _Foundations_

      Random and pseudorandom numbers, seeds
      and reproducibility. Continuous integration
      and delivery (CI/CD). Experimental design
      and statistical tests.
    ],

    [
      _Embodied intelligent systems_

      Embodiment, sensing and actuation.
      Software control architectures.
      Multi-agent systems and swarm robotics.
    ],
    [
      _Simulation_

      Robot controllers in ARGoS 3.
      Obstacle avoidance, phototaxis and
      path following. Individual and collective
      behaviour under different conditions.
    ],

    [
      _Advanced topics_

      Generative artificial intelligence,
      complex systems science, neuro-symbolic
      systems and explainability.
    ],
    [
      _Advanced topics_

      Large language models as tools.
      Integration with symbolic reasoning,
      output validation and execution traces.
      Experimental evaluation of intelligent systems.
    ],
  )
}

== Table of contents

#lead[Where each block starts]

- *Foundations · T-01 to T-06.* Systems, intelligence and autonomy lead into reasoning agents. Logic and automated reasoning share one session (35 + 55 min).
- *Embodied systems · T-07 to T-12.* Follow the Belval robot from sensing and planning to learning and swarm coordination.
- *Advanced topics · T-13 to T-16.* Complex systems and networks share one session (55 + 35 min), followed by generative AI and LLM services.

#v(0.5em)
#link("https://github.com/icr-unilu/course-2027-spring-is2/releases/latest")[Download the lecture PDFs]
