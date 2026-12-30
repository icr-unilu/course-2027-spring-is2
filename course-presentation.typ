#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, teaching-team
#import "themes/timetable.typ": timetable, first-weeks, second-weeks
#import "slide-components.typ": lead, caption

#show: embodied-theme.with([Course presentation], duration: 30)
#title-slide()

= About the course

== Teaching team

#teaching-team

#v(0.85em)
#align(center)[The two teaching assistants share the practical sessions.]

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

== Weekly schedule

#lead[14 lectures and 14 labs · 42 contact hours · 4 ECTS]

#grid(columns: (1fr, 1fr), align: top, gutter: 1.2cm,
  [
    *Lectures* (21 hours)

    Thursdays, 10:15–11:45

    *Thu 18 February*, 08:30–10:00 \
    *Fri 7 May*, 10:15–11:45 (Ascension week)
  ],
  [
    *Labs* (21 hours)

    Wednesdays, 08:30–10:00

    *Fri 19 February*, 10:15–11:45 (first lab)
  ],
)

#v(0.6em)
Rooms vary. Check the weekly timetable and Moodle for changes.

== Timetable · February to early April 2027

#timetable(first-weeks)

#v(0.45em)
#caption[No classes during the #link("https://www.uni.lu/wp-content/uploads/sites/9/2026/03/25150505/Calendrier-academique_2026-2027_v20260325.pdf")[Easter break] (27 March to 4 April). We resume with the lab on 7 April.]

== Timetable · April and May 2027

#timetable(second-weeks)

#v(0.45em)
#caption[ACME timetable · All rooms are in the Maison du Savoir (MSA). The written exam is on Tuesday 15 June, 10:00–12:00, in MSA 3.520.]

== Where to find the material

#lead[Where should I look first?]

- *Moodle* for announcements, deadlines, assessment submissions and changes to the timetable.

- #link("https://icr-unilu.github.io/course-2027-spring-is2")[*Course website*] for the overview and teaching plan.

- #link("https://github.com/icr-unilu/course-2027-spring-is2/releases/latest")[*Lecture slides*] for the latest PDF release.

- #link("https://github.com/icr-unilu/lab-2027-spring-is2")[*Lab repository*] for ARGoS3 setup instructions and experiments.

== Assessment

#grid(columns: (1fr, 1fr), align: top, gutter: 1.4cm,
  [
    #lead[50% · Written examination]

    Individual, *closed book*. \
    Bring only a _pen and calculator_.

    *Tuesday 15 June 2027* \
    10:00–12:00, MSA 3.520

    The questions cover theory and practice. We expect them to take about _90 minutes_ within the booked slot.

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

#grid(columns: (1fr, 1fr), align: top, gutter: 1.4cm,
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

#lead[Which decisions can you defend?]

- Include a *GenAI disclosure* in your report, even if you used no tools.
- Explain your design choices and how you tested them.
- Regenerate plots from the submitted data and code.
- Check every reference against the original publication.

#v(0.45em)
The #link("https://github.com/icr-unilu/course-2027-spring-is2/releases/latest/download/genai-use-policy.pdf")[*GenAI use policy*] includes examples and a disclosure template.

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

      Randomness, seeds and reproducibility across platforms. Lamport clocks, Raft and Byzantine faults.
    ],

    [
      _Embodied intelligent systems_

      Embodiment, sensing and actuation.
      Software control architectures.
      Multi-agent systems and swarm robotics.
    ],
    [
      _Simulation_

      A\* search. Robot control in ARGoS3.
      Obstacle avoidance, phototaxis, path following and robot learning.
    ],

    [
      _Advanced topics_

      Emergence, complex networks, generative models and LLM services.
    ],
    [
      _Advanced topics_

      Collective behaviour in simulation. Calling an LLM service, checking its output and replaying a trace.
    ],
  )
}

== How the 16 decks fit into 14 lectures

#lead[Two lectures each cover a pair of shorter decks]

- *Foundations · T-01 to T-06.* Systems, intelligence and autonomy lead into reasoning agents. Logic and automated reasoning share one session (35 + 55 min).
- *Embodied systems · T-07 to T-12.* Follow the Belval robot from sensing and planning to learning and swarm coordination.
- *Advanced topics · T-13 to T-16.* Complex systems and networks share one session (55 + 35 min), followed by generative AI and LLM services.

#v(0.5em)
#link("https://github.com/icr-unilu/course-2027-spring-is2/releases/latest")[Download the lecture PDFs]
