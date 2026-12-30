#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "slide-components.typ": lead, caption, commons-photo
#import "diagrams.typ": *

#show: embodied-theme.with([Systems], duration: 60)

#let sorting = json("data/examples.json").sorting

#title-slide()

= Levels of Description

== Intelligent Systems

#lead[The unit of analysis determines which properties we can explain]

#grid(columns: (1fr, 1fr), gutter: 1.2cm,
  [
    *An individual agent*

    A mobile robot selects actions on the basis of its observations, its internal state and its objectives.
  ],
  [
    *A system of agents*

    The motion of each robot changes the conditions under which the others perceive and act.
  ],
)

#v(0.55em)
Two robots can each obey a collision avoidance rule and still block one another at a doorway.

== Foundational Questions

#lead[Three levels of description]

- *Computation* concerns the operations a component performs and how they evolve in time.
- *Interaction* concerns the ways in which one component can affect another.
- *Organisation* concerns the relations that constrain the behaviour of the whole.

#v(0.55em)
Which properties of the system can we infer from the properties of its components?

= On Computer Science

== Science and Empirical Evidence

#lead[Knowledge and understanding grounded in evidence]

Science investigates the natural and social world through systematic observation, modelling and comparison with evidence#cite(label("chalmers2013science")).

- Observe a phenomenon and formulate a question.
- Build a model that could explain the observation.
- Test a prediction against new observations.

== Phenomena and Noumena

#grid(columns: (1fr, 1fr), gutter: 1.4cm,
  [#lead[Phenomena]

    Events and properties as they appear to an observer.

    A measured trajectory, a sensor reading, an observed collision.
  ],
  [#lead[Noumena]

    In Kant's terminology, things considered independently of how they appear.

    A philosophical distinction about the limits of our knowledge#cite(label("kant1998critique")).
  ],
)

#v(0.7em)
A scientific model selects properties of the phenomena and relates them through explicit assumptions#cite(label("omicini2025roots")).

== The Scope of a Model

#align(center)[
    #image("images/T-01/all-models-are-wrong-but-some-are-useful.jpeg", height: 100%)
]

== Scientific Explanation

#lead[A model can account for apparently unrelated observations]

Observers recorded bright comets in 1531, 1607 and 1682.

#v(0.3em)
In 1705, Edmond Halley used Newtonian mechanics to reconstruct their orbits. The similarity of the orbital parameters suggested that the three observations concerned *the same body*#cite(label("nasaHalley")).

#v(0.4em)
This interpretation explains the recurrence of the observations in terms of a single periodic orbit.

== Prediction and Empirical Tests

#lead[An explanation has consequences beyond the observations used to build it]

#grid(columns: (1fr, 1fr), gutter: 1.2cm, align: top,
  [
    *Prediction*

    Halley predicted that the comet would return in 1758. The observations available in 1705 constrained the orbit he used.
  ],
  [
    *Independent observation*

    The comet reappeared in 1758. Its return supplied evidence that was unavailable when Halley formulated the prediction#cite(label("nasaHalley")).
  ],
)

#v(0.55em)
The distinction also matters in computation. A model fitted to execution traces can be tested on previously unseen runs.

== Engineering Design

#lead[Designing artefacts to meet requirements under constraints]

Engineering is concerned with designing how things should work to achieve objectives#cite(label("simon1996sciences")).

- Specify the required behaviour and the constraints it must satisfy.
- Design and implement a solution.
- Evaluate it against the requirements.

#v(0.7em)
For a mobile robot, collision avoidance is a safety requirement. Reaching the destination is a separate requirement.

== A Vocabulary for Design Reviews

#lead[A design judgement depends on the specification]

#align(center)[#block(width: 16cm)[
  // Use one grid for the dividers and the labels. The original 800 × 450 image stays intact.
  #place(top + left, link("https://imgflip.com/memegenerator/354220673/Unfinished-Horse")[
    #image("images/overview/unfinished-horse.jpg", width: 100%,
      alt: "An unfinished horse, from a rough sketch on the left to shaded hindquarters on the right")
  ])
  #set text(size: 16pt)
  #let divider = grid.vline.with(start: 0, end: 1, stroke: 1.25pt + rgb("#43595e"))
  #grid(columns: (36%, 25%, 39%), rows: (9cm, auto), align: center,
    inset: (_, y) => if y == 1 { (top: 0.9em) } else { 0pt },
    divider(x: 1), divider(x: 2), [], [], [],
    [*Suboptimal*], [*Perfectible*], [*Technical excellence*],
  )
]]
#v(0.35em)
#align(center)[Suboptimality requires a criterion and a better feasible alternative.]

== The Scope of Computer Science

#lead[The phenomena surrounding computers]

Newell, Perlis and Simon connect a science with its object of study: plants for botany, animals for zoology, computers for computer science#cite(label("newell1967computer")).

#v(0.7em)
But the meaning of *computer* changes as the field develops.

The shift from isolated machines to interacting processes changes the range of phenomena to be explained.

== Algorithms and Physical Machines

#lead[Abstraction from the implementation]

Run the same controller on two processors.

- The program may produce the same sequence of commands.
- The processors may take different amounts of time to produce them.

#v(0.55em)
The timing difference matters when a controller must respond before a physical deadline#cite(label("newell1967computer")).

== An Evolving Object of Study

#lead[Definitions of computer science and computation evolve together]

#text(size: 18pt)[
#table(columns: (1fr, 4fr), inset: 6pt, stroke: 0.4pt + rgb("d8dfe1"),
  [*Period*], [*Focus*],
  [1940s], [Automatic computing],
  [1950s], [Information processing],
  [1960s], [Phenomena surrounding computers],
  [1970s], [What can be automated],
  [1980s], [Computation],
  [2000s], [Information processes, both natural and artificial],
)
]

A progression discussed by Denning#cite(label("denning2009field")).

= On Computation

== Algorithms and Interaction

#lead[Terminating algorithms and ongoing interactions]

Sorting a finite list has a clear stopping condition. A controller may keep acting for as long as the robot is in service.

#v(0.55em)
Two views help us describe both cases#cite(label("freeman2011harmful")).

- *Symbol manipulation* focuses on the representations and rules.
- *Process* focuses on how the computation evolves in time.

== Computation as Symbol Manipulation

#lead[Represent a problem, then transform its representation]

- Encode inputs and outputs using symbols.
- Specify well-defined transformation rules.
- Apply those rules to obtain a result#cite(label("conery2010symbols")).

#input-output(input: sorting.input, process: "Numeric sort", output: sorting.numeric, height: 5.2cm)

Ordering the strings lexicographically yields #raw(sorting.lexical).

== Computation as Process

#lead[Computation unfolds through changes over time]

A process is a succession of actions or changes. Frailey develops a process-oriented view of computation#cite(label("frailey2010process")).

- A program executes instructions.
- A controller repeatedly senses and acts.
- A service handles a continuing stream of requests.

#v(0.6em)
For a controller, the sequence and timing of commands form part of the observable behaviour.

== Broadening the View of Computation

#lead[The computational model matters]

Denning highlights several issues when defining computation#cite(label("denning2011computation")):
- natural and artificial processes;
- terminating and non-terminating behaviour;
- discrete and continuous descriptions.

#v(0.7em)
A controller sampling a sensor every 50 ms may miss an event that begins and ends between two samples.

== Computational Models

#lead[Different abstractions make different aspects explicit]

- A *Turing machine* formalises computation through states, symbols and transition rules.
- A *stored-program architecture* describes the organisation of a programmable computer.
- An *interactive model* makes ongoing exchanges with an environment explicit#cite(label("goldin2006interactive")).

#v(0.6em)
For a robot team, we also need to describe *interaction, location, resources and timing*.

== Machines and Transformations

#lead[Inputs, outputs and transformations]

The current input suffices to determine the output only for a memoryless deterministic machine.

- *Input:* what affects it from the outside.
- *Output:* how it affects the outside.
- *State:* the information needed to describe its subsequent evolution, given its inputs and context.

#v(0.7em)
The same low battery reading can trigger different commands on the way to the dock and while charging.

== Computing Machines

#lead[Information processing implemented by a machine]

A computing machine transforms information represented in some physical form.

- Its inputs and outputs carry information.
- Its internal state affects its behaviour.
- Its operation requires physical resources.

#v(0.7em)
To describe different implementations, we can abstract from the machinery and focus on the *computational process*.

= Basic Ontology for Computational Systems

== Computational Process

#lead[A computation takes place somewhere and evolves over time]

We model an elementary computational process as a *sequence of computational steps*.

Several such processes can interact or execute concurrently.

#input-output(process: "Control step", input: "Range", output: "Wheel speed", height: 4.7cm)

We distinguish the *process*, the *machine* on which it runs, and its *context*.

== Context for Computation

#lead[Physical constraints on computation]

#grid(columns: (1fr, 1fr), column-gutter: 1.3cm, row-gutter: 0.65em, align: center + top,
  [*Machine and resources*], [*Time and space*],
  commons-photo("T-01/raspberry-pi-4", "A Raspberry Pi 4 Model B single-board computer",
    "Raspberry_Pi_4_Model_B_-_Top.jpg", "Laserlicht", height: 5.85cm, share-alike: true),
  commons-photo("T-01/roomba-trace", "A long exposure records a cleaning robot’s paths around furniture",
    "Roomba_time-lapse.jpg", "Chris Bartle", height: 5.85cm),
  [The processor and available memory limit how much work fits in a sampling period.],
  [The exposure records 45 minutes of motion. Speed along the path requires timing data.],
)

== Timed, Spatial and Situated Computation

#lead[The context can be essential to the computation]

- *Timed computation:* when an event occurs, or how long it takes, matters.
- *Spatial computation:* location, distance or spatial relationships matter.
- *Situated computation:* behaviour depends on the environment in which computation takes place#cite(label("suchman1987plans")).

#v(0.7em)
A correct motor command can still be useless if it arrives too late or is applied in the wrong place.

== Components and Relations

#lead[Interrelated components considered as a whole]

A system comprises components connected through relationships and interactions#cite(label("bertalanffy1950outline")).

- *Components:* what the system contains.
- *Relations:* how the components are connected and affect one another.
- *Boundary:* what is included in the system under study.
- *Environment:* what is outside that boundary and interacts with it.

== Systems Beyond Computers

#lead[The same perspective applies to different kinds of components]

#table(columns: (1fr, 1.3fr, 1.6fr), inset: 8pt, stroke: 0.4pt + rgb("d8dfe1"),
  [*System*], [*Components*], [*Interactions*],
  [Organism], [Cells and organs], [Chemical and electrical signalling],
  [Transport network], [Vehicles and infrastructure], [Traffic and shared capacity],
  [Software service], [Processes and data stores], [Messages, reads and writes],
  [Robot team], [Robots and shared resources], [Movement, signals and contention],
)

#v(0.5em)
A system need not be artificial or designed for a purpose.

== Interacting Computational Systems

#lead[Processes both compute and interact]

In the interacting-system perspective, two or more computational processes carry out local computations and influence one another#cite(label("goldin2006interactive")).

#diagram("<rect x='40' y='25' width='920' height='280' rx='18' class='boundary'/><text x='65' y='60' class='accent'>Computational system</text><rect x='110' y='115' width='200' height='90' rx='12' class='node'/><text x='210' y='170' text-anchor='middle'>Process A</text><rect x='400' y='115' width='200' height='90' rx='12' class='node'/><text x='500' y='170' text-anchor='middle'>Process B</text><rect x='690' y='115' width='200' height='90' rx='12' class='node'/><text x='790' y='170' text-anchor='middle'>Process C</text><path d='M310 160 H395' class='edge'/><path d='M600 160 H685' class='edge'/><text x='500' y='265' text-anchor='middle' class='label'>Messages, shared data or shared resources</text>", height: 4cm)

The interaction rules are part of the description of the system.

== Context for a Computational System

#lead[Local resources and shared environmental conditions]

- Each process can have its own machine, resources and local state.
- Several processes can share resources and environmental conditions.
- Local and shared contexts may need to be represented together.

#v(0.7em)
Two robots have different positions and batteries, but may share a doorway, a communication channel and a task.

== Local and Shared Contexts

#lead[Interaction couples processes with distinct local states]

#diagram("<rect x='20' y='20' width='960' height='300' rx='16' class='boundary'/><text x='45' y='60' class='accent'>Shared context</text><rect x='75' y='90' width='350' height='185' rx='12' class='node'/><text x='250' y='135' text-anchor='middle'>Local context A</text><rect x='575' y='90' width='350' height='185' rx='12' class='node'/><text x='750' y='135' text-anchor='middle'>Local context B</text><circle cx='250' cy='210' r='45' fill='#c4dde7' stroke='#23373b' stroke-width='2'/><text x='250' y='220' text-anchor='middle'>A</text><circle cx='750' cy='210' r='45' fill='#c4dde7' stroke='#23373b' stroke-width='2'/><text x='750' y='220' text-anchor='middle'>B</text><path d='M300 210 H700' class='edge'/>", height: 6.2cm)

Shared context does not imply identical observations or perfectly synchronised clocks.

== The System Boundary

#lead[The same component can be a system at another level]

#diagram("<rect x='40' y='35' width='920' height='275' rx='15' class='boundary'/><text x='65' y='70' class='accent'>Building system</text><rect x='220' y='90' width='540' height='185' rx='15' class='boundary'/><text x='245' y='125' class='accent'>Room and robot</text><rect x='350' y='160' width='280' height='80' rx='12' class='node'/><text x='490' y='209' text-anchor='middle'>Robot subsystem</text>", height: 5.7cm)

The floor is external to a robot considered alone. It is internal to a room-and-robot system.

Choose the boundary according to the question you want to answer.

= Parallel, Concurrent and Distributed Systems

== Parallel and Concurrent Computation

#lead[Simultaneous execution and overlapping progress]

- *Parallel:* computations execute at the same time, for example on different processor cores.
- *Concurrent:* several activities can be in progress, including through interleaving on one processor.

#v(0.7em)
Parallel execution is one way to realise concurrency#cite(label("steen2023distributed")).

Timing assumptions and the ordering of events determine which interactions are possible.

== Distributed Computation

#lead[Computation across networked devices]

Components execute on different devices and interact through communication.

- Each device has local state and resources.
- Communication takes time and can fail.
- Different components can observe events in different orders.

#v(0.7em)
The send event precedes the corresponding receive event, even when the local clocks disagree.

== Spatial and Temporal Contexts

#lead[Where things happen and how events are related in time]

#table(columns: (1fr, 2fr), inset: 8pt, stroke: 0.4pt + rgb("d8dfe1"),
  [*Context*], [*Relevant properties of a robot team*],
  [Spatial], [Positions, distances, shared resources and communication links.],
  [Temporal], [Causal precedence, clock synchronisation and communication delays.],
)

#v(0.7em)
For Lamport’s _happened-before_ relation, two readings are concurrent if neither causally precedes the other#cite(label("lamport1978time")).

= Agents and Environment

== Agents

#lead[An autonomous system that perceives and acts in an environment]

An agent selects actions to pursue objectives using the information available to it#cite(label("wooldridge1995agents")).

For a cleaning robot:
- *Perception:* distance, light and battery readings.
- *Action:* move, turn, stop or recharge.
- *Objective:* clean an area while respecting operational constraints.

== Computational Autonomy

#lead[The agent encapsulates control over its action selection]

An external request can influence the agent without prescribing every internal step#cite(label("wooldridge1995agents")).

- The robot decides when to turn or return to its charger.
- Other agents can send information and requests.
- Its capabilities, observations and design constrain its choices.

#v(0.6em)
Autonomy concerns control; it does not imply independence from the environment.

== Actions and Perception

#lead[The agent and the environment form an interaction loop]

#agent-environment(height: 4.3cm)

Actions affect the environment. Perception provides information about it#cite(label("wooldridge1995agents")).

The environment can also change through other agents and physical processes.

== Environment and Observation

#lead[The world can contain more than the agent currently senses]

#grid(columns: (1fr, 1fr), gutter: 1.4cm,
  [*Environment state*

    Robot positions, obstacles, doors and physical conditions represented in the model.
  ],
  [*Agent observation*

    A few distance readings and a battery measurement from the robot's current location.
  ],
)

#v(0.7em)
Different world states can produce the same observation.

An agent may need memory, further sensing or interaction to distinguish them.

== Agents, Environment and System

#lead[The environment is part of the larger system under study]

#agent-environment(height: 4.1cm, system-boundary: true, agent-label: "Agent or agents")

*Agents + environment + interactions*, within a chosen boundary.

What is outside the agent can be inside the system we analyse.

== Multiple Agents in a Shared Environment

#lead[Interaction can be direct or mediated by the environment]

#diagram("<rect x='40' y='30' width='920' height='270' rx='16' class='boundary'/><text x='65' y='65' class='accent'>Shared room</text>" + robot(140,125,"Robot A") + robot(700,125,"Robot B") + "<rect x='380' y='125' width='235' height='100' rx='12' class='node'/><text x='497' y='166' text-anchor='middle' class='label'>Doorway, charger,</text><text x='497' y='195' text-anchor='middle' class='label'>floor or task</text><path d='M250 165 H375' class='edge'/><path d='M695 190 H620' class='edge'/><path d='M250 95 Q490 -10 700 95' class='edge'/><text x='485' y='92' text-anchor='middle' class='small'>messages</text>", height: 5.7cm)

Robots can exchange messages, compete for a charger or change what others encounter.

Occupying the only charging station affects the other robot through the environment.

= Conclusion

== Summing Up

#lead[From computer science to systems of interacting agents]

- A model selects what matters for a question and yields predictions we can test.
- Computation takes place in a context of resources, time and space.
- A system boundary can enclose several agents and the environment through which they interact.

== The Whole and Its Parts

#lead[Safety and progress are distinct system properties]

#diagram("<text x='500' y='33' text-anchor='middle' class='accent'>Two robots share a narrow passage</text><rect x='320' y='65' width='360' height='215' rx='8' fill='#edf3f4' stroke='#23373b' stroke-width='2'/><path d='M425 70 V275 M575 70 V275' stroke='#b4c3c6' stroke-width='7'/>" + robot(447,75,"") + robot(447,185,"") + "<text x='70' y='160' class='small'>No collision</text><text x='705' y='205' class='small'>No progress</text><text x='500' y='325' text-anchor='middle' class='accent'>Each robot waits for the other to move</text>", height: 6.5cm)

The stopping rule prevents a collision in this configuration. Guaranteeing progress requires an additional coordination mechanism, such as a priority rule.
