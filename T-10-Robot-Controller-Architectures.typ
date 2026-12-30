#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": hybrid-control, subsumption-example

#show: embodied-theme.with([Robot Controller Architectures])

#let control = json("data/examples.json").control

#title-slide()

= Deliberative Control

== The Controller in the Perception–Action Loop

#agent-environment(height: 6.75cm)

#caption[The controller maps the history of observations to actions. Its internal organisation determines when a new reading can affect the next command.]

== Two Decisions on Different Timescales

#pair(
  card([Choose a route], [A blocked door triggers a search for another way to deliver the parcel.]),
  card([Respond to an obstacle], [A person steps into the current corridor. The robot needs to adapt its motion immediately.]),
)

#v(0.5em)
The time available for braking imposes a bound on response time. A route search may take longer than this bound.

== Sense–Plan–Act

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Sense], [Update the estimated world state from observations.]),
  card([Plan], [Use that estimate and a model of actions to choose a sequence.]),
  card([Act], [Execute a step or an appropriate part of the plan, then sense again.]),
)

#v(0.5em)
A central model supports reasoning across multiple actions. Planning latency and stale state become concerns when the world changes quickly#cite(label("arkin1998behavior")).

== Where Deliberation Helps

#lead[A transition model supports reasoning about the consequences of candidate actions]

- The robot can look ahead to avoid a route that ends at a blocked door.
- Explicit action models expose why opening the door must precede crossing it.
- The plan gives the executive a sequence whose progress it can check.

= Reactive and Behaviour-Based Control

== Reactive Control

#lead[Update the command directly when relevant input changes]

- A simple rule can reduce speed or stop when clearance drops.
- The controller may maintain local state, including filtered readings or a current mode.
- Local feedback may leave the robot waiting at an obstruction that requires a different route.

== Behaviour-Based Decomposition

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Follow waypoint], [Turn towards the current route target.]),
  card([Avoid obstacle], [Steer away from nearby obstacles or stop.]),
  card([Dock], [Slow down and align with the drop-off station.]),
)

#v(0.5em)
Behaviours can have different activation conditions and propose conflicting commands. Coordination determines what reaches the actuators#cite(label("arkin1998behavior")).

== Arbitration and Fusion

#pair(
  card([Arbitration], [Select one candidate command. A stop response can take priority over waypoint following.]),
  card([Fusion], [Combine compatible proposals. Goal attraction and obstacle repulsion can contribute to a steering vector.]),
)

#v(0.5em)
#lead[Averaging two outputs can weaken or cancel a required response.]

== Exercise: Opposing Directions

#lead[Compare velocity averaging with a controller that gives priority to stopping]

#lesson-table((1fr, 1fr, 1.25fr, 1.3fr),
  table.header([Tick], [Goal], [Avoidance], [Clearance]),
  [1], [$(1,0)$], [$(-1,0)$], [Critical],
  [2], [$(1,0)$], [$(-0.6,0)$], [Critical],
)

#v(0.45em)
1. Average the two proposed velocities at each tick.
2. Repeat with a rule that commands a stop whenever clearance is critical.
3. Which tick lets an observer distinguish the controllers?

== Arbitration and Fusion at Critical Clearance

#lead[The first tick alone leaves the coordination rule ambiguous]

#lesson-table((1fr, 1.8fr, 1.8fr),
  table.header([Tick], [Mean velocity], [Stop priority]),
  ..control.rows.flatten(),
)

#v(0.45em)
A weighted average can cancel two commands without enforcing a stop. At the second tick the avoidance command weakens and the average points forward, even though clearance remains critical.

== Subsumption

#lead[Higher layers can modify signals in lower layers]

- Build layers that implement progressively richer competences.
- Behaviours can run concurrently in asynchronous modules.
- A suppressor replaces an input signal. An inhibitor blocks an output for a limited time#cite(label("brooks1986layered")).

#v(0.45em)
In ARGoS3 Lab 02 a reading of 0.25 selects *#control.first* at threshold 0.18 and *#control.second* at threshold 0.30.

== Suppression at the Motor Controller Input

#subsumption-example()

#caption[At S, avoidance replaces the input to the motor controller#cite(label("brooks1986layered")). In Lab 02 the Lua controller implements the priority by pausing the random walk during avoidance.]

= Hybrid Control

== Planning, Execution and Reaction

#hybrid-control(height: 7.1cm)

#caption[One hybrid architecture. The planner selects tasks, the executive invokes and monitors skills, and motion control closes the fast loop.]

== The Executive Connects Decisions

#lead[Each skill has preconditions, termination conditions and observable outcomes]

- Start the next skill when its preconditions are met.
- Interpret skill status such as running, succeeded or blocked.
- Respond to failure by waiting, retrying under suitable conditions or requesting a new plan.

#v(0.45em)
The executive needs a definition of success for each skill. Reaching C and dropping the parcel are distinct outcomes.

== One Obstruction, Three Responses

#lesson-table((1.05fr, 2fr, 2fr),
  table.header([Layer], [Information used], [Response]),
  [Motion control], [Current range readings], [Stop or steer within clearance limits],
  [Executive], [Blocked skill status and timing], [Wait briefly or request replanning],
  [Planner], [Updated corridor availability], [Find a route via the side corridor],
)

#v(0.45em)
While a new route is computed, the executive can suspend the current skill and motion control can maintain a stop.

== Exercise: A Stuck Door at B

#lead[The planner expects the door to open. The door skill reports failure]

1. Define the signal that the door skill sends to the executive.
2. Choose when the executive should ask for a different route.
3. Explain which component can keep the robot stationary while it waits.

== Comparing Controller Architectures

#lesson-table((1.02fr, 2fr, 2fr),
  table.header([Architecture], [Strength], [Design challenge]),
  [Deliberative], [Look ahead using explicit models], [Keep models current and planning timely],
  [Reactive / behaviour-based], [Respond quickly using current sensing], [Coordinate local behaviours towards longer-term goals],
  [Hybrid], [Combine look-ahead with timely local feedback], [Specify interfaces, responsibilities and failure handling],
)
