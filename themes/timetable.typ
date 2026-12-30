// ACME export of 14 December 2026. Each row pairs sessions in the same week.
// The dates and rooms are bookings. Topics follow the teaching plan.
#let timetable(rows) = {
  set text(size: 16pt)
  table(
    columns: (2.75fr, 2.1fr, 0.65fr, 2.1fr, 0.65fr),
    inset: (x: 6pt, y: 11pt),
    align: (left, left, center, left, center),
    stroke: (x: none, y: 0.7pt + rgb("#d1dcde")),
    fill: (_, y) => if y == 0 { rgb("#edf3f4") },
    table.header([*Lecture topic*], [*Lecture (CM)*], [*MSA*], [*Lab (TD)*], [*MSA*]),
    ..rows.flatten(),
  )
}

#let first-weeks = (
  ([Introduction & Systems], [Thu 18 Feb 08:30–10:00], [3.350], [Fri 19 Feb 10:15–11:45], [3.540]),
  ([Intelligence], [Thu 25 Feb 10:15–11:45], [3.350], [Wed 24 Feb 08:30–10:00], [3.110]),
  ([Autonomy], [Thu 4 Mar 10:15–11:45], [3.010], [Wed 3 Mar 08:30–10:00], [3.350]),
  ([Reasoning agents], [Thu 11 Mar 10:15–11:45], [3.010], [Wed 10 Mar 08:30–10:00], [3.010]),
  ([Logic & automated reasoning], [Thu 18 Mar 10:15–11:45], [3.010], [Wed 17 Mar 08:30–10:00], [3.010]),
  ([Embodied agents], [Thu 25 Mar 10:15–11:45], [3.540], [Wed 24 Mar 08:30–10:00], [3.010]),
  ([Planning], [Thu 8 Apr 10:15–11:45], [3.540], [Wed 7 Apr 08:30–10:00], [3.010]),
)

#let second-weeks = (
  ([Navigation and search], [Thu 15 Apr 10:15–11:45], [3.540], [Wed 14 Apr 08:30–10:00], [3.010]),
  ([Controller architectures], [Thu 22 Apr 10:15–11:45], [3.540], [Wed 21 Apr 08:30–10:00], [3.010]),
  ([Robot learning], [Thu 29 Apr 10:15–11:45], [3.540], [Wed 28 Apr 08:30–10:00], [3.010]),
  ([Swarm robotics], [Fri 7 May 10:15–11:45], [3.540], [Wed 5 May 08:30–10:00], [3.350]),
  ([Complex systems & networks], [Thu 13 May 10:15–11:45], [3.110], [Wed 12 May 08:30–10:00], [3.010]),
  ([Generative AI], [Thu 20 May 10:15–11:45], [3.110], [Wed 19 May 08:30–10:00], [3.010]),
  ([LLM as a service], [Thu 27 May 10:15–11:45], [3.110], [Wed 26 May 08:30–10:00], [3.010]),
)
