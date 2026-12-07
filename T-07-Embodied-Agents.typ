#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "slide-components.typ": lead, caption, pair, card
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": belval-map, braitenberg-vehicles

#let hangzhou-credit = [
  Photos: Matteo Magnini, #link("https://github.com/icr-unilu/course-2026-winter-stai/blob/98d81d687bee2248af50d4034c07b7ba51055913/01-artificial-intelligence-101.typ")[STAI · Artificial Intelligence 101]. Cropped for these slides.
]

#let robot-photo(filename, height) = block(
  width: 100%, height: height, clip: true, radius: 4pt,
  image("images/T-07/" + filename, width: 100%, height: 100%, fit: "cover"),
)

#let companion-photo(filename, name, description) = grid(
  columns: (1.1fr, 1fr), gutter: 12pt, align: left + horizon,
  robot-photo(filename, 4cm),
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
      #robot-photo(filename, 7.9cm)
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
  card([Situatedness], [The agent acquires information and acts in its current environment.]),
  card([Autonomy], [The agent can make some decisions without immediate external control.]),
)

#v(0.45em)
A human may choose the destination while the robot selects how to move#cite(label("mataric2007robotics"))#cite(label("roli2019robotics")).

== From World State to Sensor Reading

#lead[Could two different situations give the robot the same reading?]

- The world includes the robot's pose, obstacles and the door's actual condition.
- The robot receives measurements such as range readings or wheel rotation.
- It estimates relevant quantities from measurements, prior information and often a history of actions.

== The Body Changes the Task

#pair(
  card([Sensing], [The robot's sensor position and field of view determine when a person approaching a corner becomes visible.]),
  card([Actuation], [The robot's width, turning ability and braking distance determine which manoeuvres are feasible.]),
)

#v(0.5em)
A corridor that looks passable on the map may be too narrow for a loaded robot.

== Feedback and Operating Conditions

#lead[Compare the intended motion with the motion actually observed]

- Wheel slip changes the relation between commanded and actual motion.
- Feedback lets the controller correct some deviations as it moves.
- The robot's operating conditions specify where its sensing and motion can be expected to work.

#v(0.4em)
A controller calibrated for a dry floor may need other settings on a slippery surface.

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
    #align(center, image("images/T-07/shakey.jpg", height: 8.35cm))
    #v(0.2em)
    #caption[
      Shakey at the Computer History Museum.
      #link("https://commons.wikimedia.org/wiki/File:SRI_Shakey_robot,_1969,_Computer_History_Museum.jpg")[The wub],
      #link("https://creativecommons.org/licenses/by-sa/4.0/")[CC BY-SA 4.0]. Resized.
    ]
  ],
)

= Braitenberg Vehicles

== Predict the First Turn

#braitenberg-vehicles()

#caption[The same light is ahead and to the left. An excitatory link speeds up a wheel. An inhibitory link slows it down.]

== Four Circuits, Four Behaviours

#braitenberg-vehicles(reveal-turn: true)

#caption[The arrows show initial turns. The wiring also changes how speed varies with the light intensity#cite(label("braitenberg1984vehicles")).]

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
  card([Robot frame], [A range measurement reports a person ahead and to the left.]),
  card([Map frame], [A waypoint identifies the junction regardless of the robot's heading.]),
)

== What Should the Robot Estimate?

#lead[Choose the estimate that the next decision needs]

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

== Debrief: Which Loop Closes?

#pair(
  card([Navigation], [At the junction, choose a corridor using the current route and what is known about access.]),
  card([Motion], [Approach slowly near the corner and adjust motion as new measurements arrive.]),
)

#v(0.5em)
The delivery objective constrains both decisions. The two decisions need different information and timing.

== Where the Next Lectures Start

#lead[At every level, ask what the robot senses, what it can do and how the environment can change.]

- *Planning and navigation* select actions and find a feasible route.
- *Control and learning* determine how the robot executes a skill and improves it through experience.
- *Swarm robotics* extends the delivery task to interacting robots.
