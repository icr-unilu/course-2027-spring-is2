#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "slide-components.typ": lead, caption, pair, card, artwork
#import "themes/robotics-diagrams.typ": belval-map, double-bridge

#show: embodied-theme.with([Complex Systems Science 101], duration: 55)

// Shared CSS meeting (55 min for this deck + 35 min for T-14):
// Use the opening, the two-scale comparison and the Belval queue example.
// Then focus on Logistic Map I–III, Sensitivity to Initial Conditions and Entropy.
// Use the remaining slides when this deck has a full 90-minute meeting.
#let plot = artwork.with("T-13")

#let dynamics = json("data/examples.json").dynamics

#title-slide()

= Emergence and Self-Organisation

== A Queue at Belval

#belval-map(door: "open", height: 6.1cm)

#caption[The choice of route is an individual decision. The length of the queue at B is a property of the fleet and its environment.]

== Collective Path Selection

#lead[Route length affects the timing of reinforcement]

#double-bridge(height: 5.2cm)

#caption[At constant speed, the shorter branch takes half as long to traverse. Ants returning along it can reinforce the trail sooner#cite(label("goss1989shortcuts")).]

== Micro and Macro

#lead[Describe the same system at two scales]

#pair(
  card([Micro], [An ant deposits pheromone and tends to follow stronger trails.]),
  card([Macro], [A colony allocates a large fraction of traffic to one route.]),
)

#v(0.5em)
Measure the macro pattern as the fraction of crossings on each branch over time.

== From Individual Choices to a Queue

#pair(
  card([Individual rule], [Prefer the shorter route and wait when the robot ahead is stopped.]),
  card([Fleet observation], [Several robots queue at B while the side corridor through D stays free.]),
)

#v(0.5em)
No individual rule mentions a queue. To explain how one *emerges*, compare the arrival rate at B with the number of robots that can pass per minute#cite(label("anderson1972more")).

== Self-Organisation

#lead[Local feedback can sustain collective order]

#pair(
  card([Reinforcement], [More crossings deposit more pheromone and can attract more ants.]),
  card([Dissipation], [Evaporation weakens trails when traffic declines.]),
)

#v(0.5em)
On symmetric branches, early fluctuations can be amplified. Compare independent runs before drawing a conclusion.

== Inferring Local Interactions from a Flock

#lead[Different neighbourhood rules can produce similar flock shapes]

#grid(columns: (1.1fr, 1fr), gutter: 15pt, align: horizon,
  [
    #align(center)[#image("images/T-13/starling-flock.jpg", height: 7.3cm, alt: "Starlings gathered above the horizon at sunset in Tøndermarsken")]
    #caption[Starlings in Denmark. #link("https://commons.wikimedia.org/wiki/File:Sort_sol_pdfnet.jpg")[Tommy Hansen / PDFnet], public domain.]
  ],
  [
    A metric rule selects birds within a given distance. A topological rule selects a fixed number of nearest neighbours.

    #v(0.45em)
    Track individual positions as the flock spreads. Compare a fixed interaction radius with a fixed number of neighbours#cite(label("ballerini2008flock")).
  ],
)

= Dynamics and Feedback

// Core dynamics slides: state and update rule, logistic map (I–III), sensitivity.

== State and Update Rule

#lead[A model specifies how a state evolves]

#align(center)[$ x_(t+1) = f(x_t; r) $]

- *State* $x_t$ records the information needed at step $t$.
- *Parameter* $r$ sets a condition of the model.
- *Trajectory* is the sequence of states from a chosen $x_0$#cite(label("roli2019complex")).

== A Discrete Model of the Queue

#lead[Three robots wait at B. Two arrive and the door admits one.]

#align(center)[$ q_(t+1) = max(0, q_t + a_t - d_t) $]

- $q_t$ robots are waiting. During the interval $a_t$ arrive and at most $d_t$ can pass.
- The next queue size is $3 + 2 - 1 = #dynamics.queue$.
- If the gap persists, the queue keeps growing in this model.

#v(0.4em)
Diverting one arrival per interval balances arrivals and departures. The existing queue remains.

== Logistic Map (Part I)

#lead[A discrete model of population growth]

#align(center)[$ x_(t+1) = f_r (x_t) = r x_t (1 - x_t), quad x_t in [0,1], quad r in [0,4] $]

- $x_t$ is the normalised population at generation $t$.
- The growth factor $r(1-x_t)$ decreases as the population increases.
- Fixing $r$ and the initial state $x_0$ determines the entire trajectory#cite(label("may1976logistic")).

#v(0.3em)
For $r = 2$ and $x_0 = 0.25$, the first two iterations give $x_1 = #dynamics.x1$ and $x_2 = #dynamics.x2$.

== Logistic Map (Part II)

#lead[Fixed points are intersections of the map with the diagonal]

#plot("logistic-function", "The three parabolas cross the diagonal at zero and at 1 minus 1/r.", width: 69%)

#caption[Solving $f_r (x) = x$ gives $0$ and, for $r > 1$, $x^* = 1 - 1/r$. At the latter, $f'_r (x^*) = 2 - r$, so small perturbations decay for $1 < r < 3$.]

== Logistic Map (Part III)

#lead[Time series for $x_(t+1) = r x_t (1 - x_t)$ with $x_0 = 0.23$]

#plot("logistic-trajectories", "Each dot represents one iterate from step 0 through 32. The orbits approach a fixed point, alternate between two values, or vary irregularly.", width: 97%)

#caption[Each dot is an iterate. At $r = 2.8$ the attracting fixed point is $x^* approx #dynamics.fixed$. At $r = 3.2$ the attracting cycle has period two, with values near $#dynamics.low$ and $#dynamics.high$.]

== Sensitivity to Initial Conditions

#lead[Two trajectories of the same map with $r=3.9$]

#plot("logistic-sensitivity", "Absolute separation on a logarithmic scale for 61 successive pairs of iterates. Separation varies over several orders of magnitude.", width: 84%)

#caption[For $x_0 = 0.23$ and $x'_0 = 0.230001$, the distance $abs(x_t - x'_t)$ grows from $10^(-6)$ to about $#dynamics.gap$ at $t=20$. It can also decrease between successive steps.]

== Bifurcations

#lead[As $r$ increases, a fixed point loses stability and a cycle appears]

#plot("logistic-bifurcation", "Logistic map over r from 2.8 to 4, with period doubling and periodic windows.", width: 72%)

#caption[For each $r$ from 2.8 to 4 in steps of 0.001, start at $x_0 = 0.23$, discard 1,000 iterations and plot the next 128. Periodic windows recur within the irregular region#cite(label("may1976logistic")).]

== Attractors and Transients

#lead[Initial behaviour and long-run behaviour answer different questions]

- A *transient* is the behaviour before the trajectory settles into its sustained regime.
- An attracting fixed point and an attracting cycle are examples of *attractors*.
- In a finite simulation, the chosen warm-up and observation window affect the estimate.

= Boolean Networks

== A Network Can Have Its Own State

#lead[Each node has a state and updates from its inputs]

- A node is either off (0) or on (1).
- A Boolean rule determines its next value from the states it reads.
- A synchronous update applies all rules to the previous global state#cite(label("kauffman1969metabolic")).

#v(0.5em)
For a finite deterministic network, some state eventually repeats. From that point the trajectory follows a cycle, possibly of length one.

== Exercise: Propagation of a Perturbation

#lead[Start at $(A,B)=(0,0)$ and change only $A$ in a second copy]

#align(center)[$ (A', B') = (A or B, A or B) $]

1. Apply the same rule once in both copies.
2. Count the bits that differ before and after the update.
3. Predict what happens on the following step.

== Hamming Distance Between Trajectories

#lead[Hamming distance counts positions with different values]

#table(columns: (1.35fr, 1fr, 1fr, 1fr), inset: 9pt,
  stroke: (x: none, y: 0.6pt + rgb("#d1dcde")),
  table.header([*Step*], [*Reference*], [*Perturbed*], [*Distance*]),
  ..dynamics.hamming.flatten(),
)

#v(0.5em)
The perturbation reaches B after one step. Replacing both OR gates with AND gates would instead bring both copies to $(0,0)$ in one step.

== Order, Sensitivity and Criticality

#lead[The effect of a perturbation depends on the rules and the network]

- Input connectivity limits which nodes a change can reach.
- Boolean functions determine whether an altered input changes the output.
- To study a transition between decay and growth, vary connectivity across many networks and initial states.

#v(0.5em)
A single irregular trajectory is insufficient evidence of criticality. Compare sizes and parameter values before interpreting a simulation.

= Measuring Collective Behaviour

== Shannon Entropy of a Binary Choice

#lead[Let $p$ be the probability that a crossing uses the left branch]

#align(center)[$ H(X) = -sum_x p(x) log_2 p(x) $]

#grid(columns: (1.35fr, 1fr), gutter: 0.8cm, align: horizon,
  plot("binary-entropy", "Binary entropy in bits rises from zero to one at p = 0.5 and falls symmetrically to zero.", width: 100%),
  [
    *One branch only* gives zero uncertainty.

    A *90–10 split* gives $#dynamics.entropy$ bits per choice.

    *Equal probabilities* maximise entropy at one bit#cite(label("shannon1948communication")).
  ],
)

== Entropy and Structure

#lead[Two processes with the same marginal distribution]

#pair(
  card([Alternation], [Choose the first branch by a fair coin toss. Each subsequent crossing uses the other branch.]),
  card([Independent choices], [Toss a fair coin for every crossing. Earlier crossings carry no information about the next choice.]),
)

#v(0.55em)
Both processes have $P(L) = P(R) = 1/2$ and $H(X_t) = 1$ bit. They differ in the conditional distribution of $X_(t+1)$ given $X_t$.

== Mutual Information

#lead[Information shared by successive branch choices]

#align(center)[$ I(X_t; X_(t+1)) = H(X_(t+1)) - H(X_(t+1) | X_t) $]

#table(columns: (1.6fr,1fr,1fr,1fr), inset: 9pt, stroke: (x: none, y: 0.6pt + rgb("#d1dcde")),
  table.header([*Process*], [*Marginal*], [*Conditional*], [*Shared*]),
  ..dynamics.info.flatten(),
)

#v(0.5em)
For the alternating process, observing a single choice determines the next one. Mutual information measures dependence. Establishing causation requires additional assumptions.

== Exercise: Remove the Trail Signal

#lead[What evidence would show that trail sensing drives branch selection?]

1. Choose a baseline that removes pheromone sensing while preserving the motion rules.
2. State which starting conditions and route lengths should be matched.
3. Select a metric and decide what constitutes an independent run.

#v(0.4em)
An example outcome is the fraction using the shorter branch after a fixed warm-up, compared across independent runs.

== From Pattern to Mechanism

#lead[An alternative explanation for asymmetric traffic is a bias in the arena]

- Identify the interaction that could produce the collective pattern.
- Change a parameter or remove a mechanism and compare trajectories.
- Choose measurements that distinguish the explanations.

#v(0.4em)
In a robot network we can vary the topology while keeping the forwarding rule fixed.
