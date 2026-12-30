#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "slide-components.typ": lead, caption, pair, card
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": belval-map, braitenberg-vehicles

#let hangzhou-credit = [
  Photos: Matteo Magnini, #link("https://github.com/icr-unilu/course-2026-winter-stai/blob/98d81d687bee2248af50d4034c07b7ba51055913/01-artificial-intelligence-101.typ")[STAI · Artificial Intelligence 101]. Cropped for these slides.
]

#let robot-photo(filename, height, subject) = block(
  width: 100%, height: height, clip: true, radius: 4pt,
  image("images/T-07/" + filename, width: 100%, height: 100%, fit: "cover", alt: subject),
)

#let companion-photo(filename, name, description) = grid(
  columns: (1.1fr, 1fr), gutter: 12pt, align: left + horizon,
  robot-photo(filename, 4cm, name.text),
  [
    #text(weight: "semibold", size: 17pt, name)
    #v(3pt)
    #text(size: 14pt, fill: rgb("#53666a"), description)
  ],
)

#let hangzhou-gallery(filename, name, description, first, second) = [
  #grid(
    columns: (1.2fr, 1fr), gutter: 18pt, align: top,
    [
      #robot-photo(filename, 7.9cm, name.text)
      #v(6pt)
      #text(weight: "bold", size: 21pt, name)
      #h(9pt)
      #text(size: 15pt, fill: rgb("#53666a"), description)
    ],
    stack(dir: ttb, spacing: 10pt, first, second),
  )
  #v(0.25em)
  #caption(hangzhou-credit)
]

#show: embodied-theme.with([Embodied Agents])

#title-slide()

= Bodies in Environments

== Embodied AI in Hangzhou

#hangzhou-gallery(
  "delivery-robot.jpg", [Delivery robot], [Navigates a building],
  companion-photo("coffee-station.jpg", [Coffee station], [Positions a cup and pours.]),
  companion-photo("humanoid-bartender.jpg", [Humanoid bartender], [Manipulates objects at a counter.]),
)

== Locomotion Beyond Corridors

#hangzhou-gallery(
  "unitree-quadruped.jpg", [Unitree quadruped], [Steps over uneven terrain],
  companion-photo("agricultural-robot.jpg", [Agricultural robot], [Works between plant rows.]),
  companion-photo("rover.jpg", [Rover prototype], [Traverses a rough surface.]),
)

== A Delivery Robot at Belval

#lead[Carry a parcel from the lab to a drop-off point]

#belval-map()

#caption[A schematic route. A is the lab and C is the delivery point. Edge labels are simplified travel costs.]

== The Agent–Environment Loop

#agent-environment(height: 7cm)

#caption[Wheel commands change the robot's pose. This changes what its sensors observe next.]

== Embodiment, Situatedness and Autonomy

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Embodiment], [The body determines how the agent can sense and act.]),
  card([Situatedness], [The meaning of a reading depends on where and when the agent takes it.]),
  card([Autonomy], [The agent can make some decisions without immediate external control.]),
)

#v(0.45em)
A human may choose the destination while the robot selects how to move#cite(label("mataric2007robotics"))#cite(label("roli2019robotics")).

== From World State to Sensor Reading

#lead[One range reading, two possible worlds]

The front sensor reports an obstacle 80 cm away.

#pair(
  card([At the junction], [The door is closed. The robot can request that it be opened.]),
  card([In the corridor], [Another robot is waiting ahead. It may move on its own.]),
)

#v(0.5em)
This is *perceptual aliasing*. Distinct states produce the same observation, even though they call for different actions.

== The Body Changes the Task

#pair(
  card([Sensing], [The robot's sensor position and field of view determine when a person approaching a corner becomes visible.]),
  card([Actuation], [The robot's width, turning ability and braking distance determine which manoeuvres are feasible.]),
)

#v(0.5em)
A corridor that looks passable on the map may be too narrow for a loaded robot.

== Feedback and Operating Conditions

#lead[For pure rolling, a wheel of radius $r$ advances $r Delta phi$ as it turns through $Delta phi$ radians]

- Wheel slip changes the relation between commanded and actual motion.
- Feedback lets the controller correct some deviations as it moves.
- The robot's operating conditions specify where its sensing and motion can be expected to work.

#v(0.4em)
Encoders measure rotation. A landmark provides an independent estimate of displacement when both wheels slip.

= A Brief History of Robotics

== From Preset Motion to Feedback and Planning

#grid(columns: (1.45fr, 1fr), gutter: 20pt, align: horizon,
  [
    #lead[Preset motion]
    #linebreak()
    Leonardo's cart encoded a sequence of movements mechanically.
    #v(0.5em)
    #lead[Sensor feedback]
    #linebreak()
    Light and contact signals changed how Grey Walter's tortoises moved#cite(label("winfield2012robotics")).
    #v(0.5em)
    #lead[Symbolic planning]
    #linebreak()
    Shakey used a model of its surroundings to plan a sequence of actions#cite(label("nilsson1984shakey")).
  ],
  [
    #align(center, image("images/T-07/shakey.jpg", height: 7.8cm, alt: "Shakey with a camera mounted above its wheeled base"))
    #v(0.2em)
    #caption[
      Shakey at the Computer History Museum.
      #link("https://commons.wikimedia.org/wiki/File:SRI_Shakey_robot,_1969,_Computer_History_Museum.jpg")[The wub],
      #link("https://creativecommons.org/licenses/by-sa/4.0/")[CC BY-SA 4.0]. Resized.
    ]
  ],
)

= Braitenberg Vehicles

== Exercise: Braitenberg Vehicles

#braitenberg-vehicles()

#caption[The left sensor receives more light. Excitation speeds up the connected wheel and inhibition slows it down. For each vehicle, derive the relative wheel speeds and the direction of the turn.]

== Four Circuits, Four Behaviours

#braitenberg-vehicles(reveal-turn: true)

#caption[The slower wheel is on the inside of the turn. Vehicles 2b and 3a both turn towards the light. As illumination increases, 2b accelerates and 3a slows down#cite(label("braitenberg1984vehicles")).]

== Try It: Braitenberg Playground

#lead[Change the wiring while keeping the light and starting pose fixed]

1. In #link("https://www.braitenberg.world/")[*Braitenberg World*], compare same-side and crossed excitatory links.
2. Check the first turn, then watch the trajectories diverge.
3. Move the light or add a second source and predict what will change.

#v(0.5em)
The #link("https://www.webandcircuits.com/lab/vehicles/")[*Vehicle Builder Sandbox*] also lets you compare all four presets shown here.

= Designing for the Physical Task

== Frames of Reference

#belval-map(height: 5.25cm)

#pair(
  card([Robot frame], [An obstacle lies ahead and to the left. The bearing changes when the robot turns.]),
  card([Map frame], [A waypoint identifies the junction regardless of the robot's heading.]),
)

== State Estimation for Control

#lead[The task determines which state variables matter]

- *For stopping:* distance to obstacles along the current direction of travel.
- *For following a route:* pose relative to the next waypoint.
- *For choosing a route:* whether the door or corridor is currently passable.

#v(0.45em)
These estimates use different evidence and may be updated at different rates.

== Exercise: The Blind Corner

#lead[A person may step out just beyond the corner]

1. Identify an observation the robot can use before and after the person becomes visible.
2. Name a relevant physical limit of the body.
3. Choose an action when visibility is poor and an action when the path becomes obstructed.

== Navigation and Motion Control

#pair(
  card([Navigation], [At the junction, choose a corridor using the current route and what is known about access.]),
  card([Motion], [Approach slowly near the corner and adjust motion as new measurements arrive.]),
)

#v(0.5em)
The motion controller can brake when an obstacle appears, even while the planner is computing a new route.

== From Individual to Collective Behaviour

- *Planning and navigation* select actions and find a feasible route.
- *Control and learning* determine how the robot executes a skill and improves it through experience.
- *Swarm robotics* extends the delivery task to interacting robots.
