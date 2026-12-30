#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, commons-photo
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": belval-map, double-bridge, retrieval-controller

#show: embodied-theme.with([Swarm Robotics])

#let swarm = json("data/examples.json").swarm

#title-slide()

= From One Robot to a Group

== Twelve Delivery Robots at Belval

#belval-map(height: 6.6cm, door: "open")

#caption[Each robot minimises its own travel cost. At B, the shared doorway limits the number of robots that can pass per minute.]

== Coordination Through Local Interactions

#agent-environment(height: 6.65cm, agent-label: "One robot")

#caption[Other robots are part of each robot's environment. Their actions can change what it senses and what it can do next.]

== Swarm Robotics

#lead[Collective behaviour emerges from local interactions]

#grid(columns: (1.1fr, 1fr), gutter: 1.1cm, align: horizon,
  commons-photo("T-12/kilobots", "A researcher setting up a group of Kilobots on a tabletop",
    "Playing_with_Kilobots.jpg", "QuarkyTale", height: 6.35cm, share-alike: true),
  [
    Each Kilobot acts locally. Interactions can produce a pattern across the group#cite(label("brambilla2013swarm"))#cite(label("roli2019swarm")).

    *Scalability* concerns the effect of group size on performance. *Robustness* concerns the effect of disturbances and individual failures.
  ],
)

== Group Size and Performance

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Parallel work], [Multiple robots can retrieve different objects at the same time.]),
  card([Redundancy], [Another robot can take over a task when it has the required capabilities and access.]),
  card([Interference], [Robots may block each other or compete for space at the drop-off point.]),
)

#v(0.5em)
If four robots deliver 8 parcels per minute and eight deliver 12, total throughput rises by #swarm.increase. Throughput per robot falls from #swarm.before to #swarm.after parcels per minute.

= Stigmergy and Self-Organisation

== Coordination Through a Shared Environment

#pair(
  card([Direct interaction], [A robot broadcasts its local position and a nearby robot receives the message.]),
  card([Stigmergy], [A robot leaves a local mark. Later robots change their actions after sensing that mark.]),
)

#v(0.5em)
A persistent mark allows two robots to coordinate even when they visit the same location at different times.

== Ant Foraging: The Double Bridge

#lead[Two routes connect the nest to a food source]

#grid(columns: (1fr, 1.12fr), gutter: 1.0cm, align: horizon,
  commons-photo("T-12/ant-trail", "A column of ants following a common trail across the ground",
    "Ants_walking_in_line_back_to_their_nest.jpg", "Jidapa Promdech", height: 5.85cm, share-alike: true),
  [
    #double-bridge(height: 5.5cm)
    #caption[One module of the double bridge. Lengths are measured between the two junctions.]
  ],
)

#v(0.35em)
Goss et al. varied the ratio of branch lengths and counted the crossings on each branch. The diagram shows the 2:1 condition#cite(label("goss1989shortcuts")).

== Positive Feedback in Trail Formation

#lead[The first ants to return can change the next ants’ choice]

1. Exploring ants deposit pheromone. Returning sooner can reinforce a short branch earlier.
2. Later ants are more likely to choose a better-marked branch.
3. Evaporation weakens a trail once ants stop reinforcing it.

#v(0.45em)
Early variation gets amplified. With equal branches, an initial fluctuation can favour either side#cite(label("goss1989shortcuts")).

== Translate the Mechanism to Robots

#lesson-table((1.3fr, 1.95fr, 1.9fr),
  table.header([Mechanism], [Ant colony], [Possible robot implementation]),
  [Write locally], [Deposit pheromone on the trail], [Boost a local marker after a successful trip],
  [Read locally], [Prefer a stronger trail probabilistically], [Bias branch choice using nearby marker values],
  [Forget], [Pheromone decays over time], [Reduce the recorded signal as it ages],
)

#v(0.4em)
A persistent marker can keep attracting robots to a corridor after it closes. Decay limits how long the obsolete information affects routing.

= Division of Labour

== Task Allocation by Response Thresholds

#lead[Recruitment depends on the task stimulus and individual thresholds]#cite(label("bonabeau1998thresholds"))

- In response-threshold models of insect colonies, a task has an associated stimulus.
- An individual with a lower threshold is more likely to respond at the same stimulus level.
- For delivery robots, a locally visible backlog can be the stimulus. Idle robots decide whether to join.

== A Probabilistic Response Threshold

#align(center)[$ P("start" | s, theta_i) = s^2 / (s^2 + theta_i^2) $]

#grid(columns: (1.3fr, 1fr), gutter: 0.95cm, align: horizon,
  image("images/T-12/response-threshold.svg", width: 100%,
    alt: "At stimulus 2 the probability of starting is 0.8 for threshold 1 and 0.2 for threshold 4."),
  [
    For a stimulus $s >= 0$, robot $i$ starts working with probability $1/2$ when $s = theta_i > 0$.

    At $s = 2$, the two robots respond with probabilities $#swarm.low$ and $#swarm.high$ respectively.
  ],
)

#caption[Fixed response thresholds with exponent two#cite(label("bonabeau1998thresholds")).]

== Case Study: Distributed Object Retrieval

#lead[Robots have to find scattered objects and bring them back to the nest]

- An idle robot decides when to search.
- Each robot detects objects and landmarks using its own sensors.
- A local controller handles searching, retrieving and returning.

#v(0.45em)
Labella and colleagues tested the controller with physical robots and in simulation#cite(label("labella2006division")).

== An Individual Retrieval Controller

#retrieval-controller(height: 7.1cm)

#caption[Each robot executes this controller. Departure from rest is probabilistic. Search ends on a detection or a timeout#cite(label("labella2006division")).]

== Adaptation From Local Experience

#pair(
  card([Successful retrieval], [Increase the robot's probability of leaving the nest to search again.]),
  card([Search timeout], [Decrease the probability of leaving after the unsuccessful trip.]),
)

#v(0.5em)
Robots with different local histories can spend different amounts of time searching#cite(label("labella2006division")).

== Evaluating Adaptive Task Allocation

#lead[Performance and efficiency measure different effects of adaptation]

- Compare adaptive departure probabilities with a control group using a fixed probability.
- Use matched scenarios for where and when objects appear.
- Measure retrieval performance and efficiency. The efficiency index divides the number of retrieved objects by the sum of robots' time on duty.

#v(0.45em)
The study reported efficiency gains from adaptation in its test settings and identified interference as group size increased#cite(label("labella2006division")).

= Designing and Evaluating a Swarm

== Specialisation by Assignment or by Body

#pair(
  card([Task allocation], [Comparable robots can choose whether to search, retrieve or rest. Their activity can change as conditions change.]),
  card([Different bodies], [Swarmanoid combines foot-bots for ground motion, hand-bots for manipulation and eye-bots for aerial sensing.]),
)

#v(0.5em)
Changing the physical capabilities changes which robots can take over each task#cite(label("dorigo2013swarmanoid")).

== Exercise: Test the Delivery Swarm

#lead[Only one robot can enter the drop-off lane at a time]

1. Give each robot a local rule for deciding when to enter or wait.
2. Name the observation the rule requires. Explain how the robot obtains it.
3. Design a comparison across two group sizes and choose one performance and one interference measure.

== From Local Rules to Evidence

#lead[A collective pattern can have several explanations]

- Specify what each robot senses, what it can do and what information it can share.
- Identify the collective outcome and the feedback that could produce it.
- Test whether the outcome persists under congestion, component failures and changes in task demand.
