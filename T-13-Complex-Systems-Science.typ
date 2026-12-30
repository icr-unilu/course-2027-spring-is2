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

#title-slide()

= Emergence and Self-Organisation

== A Queue at Belval

#belval-map(door: "open", height: 6.1cm)

#caption[In Swarm Robotics, the robots chose their own routes. Can those choices make a queue form at B even when every robot follows its controller correctly?]

== Why Does One Trail Dominate?

#lead[If the two branches were equally long, would traffic split evenly?]

#double-bridge(height: 5.2cm)

#caption[Compare how often each branch is chosen over time#cite(label("goss1989shortcuts")).]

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

== What Can One Photograph Explain?

#lead[Can the outline of a flock tell us which birds influence each other?]

#grid(columns: (1.1fr, 1fr), gutter: 15pt, align: horizon,
  [
    #align(center)[#image("images/T-13/starling-flock.jpg", height: 7.3cm, alt: "Starlings gathered above the horizon at sunset in Tøndermarsken")]
    #caption[Starlings in Denmark. #link("https://commons.wikimedia.org/wiki/File:Sort_sol_pdfnet.jpg")[Tommy Hansen / PDFnet], public domain.]
  ],
  [
    Suppose each bird responds to its six nearest neighbours. What alternative rule might produce a similar silhouette?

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
- *Trajectory* is the sequence of states from a chosen $x_0$.

== When Does a Queue Grow?

#lead[Three robots wait at B. Two arrive and the door admits one.]

#align(center)[$ q_(t+1) = max(0, q_t + a_t - d_t) $]

- $q_t$ robots are waiting. During the interval $a_t$ arrive and at most $d_t$ can pass.
- The next queue size is $3 + 2 - 1 = 4$.
- If the gap persists, the queue keeps growing in this model.

#v(0.4em)
Divert one arrival per interval to D. Does the queue at B shrink, or merely stop growing?

== Logistic Map (Part I)

#lead[A single nonlinear rule can produce several kinds of behaviour]

#align(center)[$ x_(t+1) = r x_t (1 - x_t), quad 0 <= x_t <= 1, quad 0 <= r <= 4 $]

- Read $x_t$ as a normalised population in a toy model.
- The factor $(1 - x_t)$ limits growth as population increases.
- With $r=2$ and $x_0=0.25$, the next state is $0.375$#cite(label("may1976logistic")).

== Logistic Map (Part II)

#lead[Test what happens to a small perturbation]

A fixed point $x^*$ satisfies $f(x^*) = x^*$. Perturb it and iterate again.

#pair(
  card([Attracting], [Nearby states return towards the fixed point.]),
  card([Repelling], [Sufficiently small nonzero perturbations grow locally.]),
)

#v(0.5em)
At $r=2$, both $0$ and $0.5$ are fixed points. Starting at $0.25$, which one do we approach?

== Logistic Map (Part III)

#lead[Changing one parameter changes the long-run dynamics]

#plot("logistic-trajectories", "Logistic map: convergence at r=2.8, a period-two cycle at r=3.2 and irregular dynamics at r=3.9", width: 90%)

#caption[All three runs start at $x_0=0.23$. The plots show steps 40–64. Which trajectories revisit the same values?]

== Sensitivity to Initial Conditions

#lead[Nearby trajectories can diverge under the same deterministic rule]

#plot("logistic-sensitivity", "Overlaid traces for two nearby initial states at r=3.9", width: 76%)

#caption[$r=3.9$, $x_0=0.23$ and $x'_0=0.230001$. At which step can you first distinguish the two curves at this scale?]

== Bifurcations

#lead[The stable regime can change as a parameter varies]

#plot("logistic-bifurcation", "Late iterates of the logistic map plotted against r, showing period doubling and periodic windows", width: 78%)

#caption[Late iterates over a parameter sweep. Bands with a few branches reveal periodic windows#cite(label("may1976logistic")).]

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

== Exercise: Does One Changed Bit Spread?

#lead[Start at $(A,B)=(0,0)$ and change only $A$ in a second copy]

#align(center)[$ (A', B') = (A or B, A or B) $]

1. Apply the same rule once in both copies.
2. Count the bits that differ before and after the update.
3. Predict what happens on the following step.

== Does a Perturbation Spread?

#lead[How many bits differ at each step?]

#table(columns: (1.35fr, 1fr, 1fr, 1fr), inset: 9pt,
  stroke: (x: none, y: 0.6pt + rgb("#d1dcde")),
  table.header([*Step*], [*Reference*], [*Perturbed*], [*Distance*]),
  [Initial], [$(0,0)$], [$(1,0)$], [1 bit],
  [First update], [$(0,0)$], [$(1,1)$], [2 bits],
  [Second update], [$(0,0)$], [$(1,1)$], [2 bits],
)

#v(0.5em)
The perturbation *spreads* to B, then persists. Under which replacement rule would the two copies return to the same state?

== Order, Sensitivity and Criticality

#lead[The effect of a perturbation depends on the rules and the network]

- Input connectivity limits which nodes a change can reach.
- Boolean functions determine whether an altered input changes the output.
- To study a transition between decay and growth, vary connectivity across many networks and initial states.

#v(0.5em)
A single irregular trajectory is insufficient evidence of criticality. Compare sizes and parameter values before interpreting a simulation.

= Measuring Collective Behaviour

== Entropy

#lead[How uncertain is the branch taken by a randomly chosen ant?]

#align(center)[$ H(X) = -sum_x p(x) log_2 p(x) $]

#pair(
  card([All ants choose left], [One possible outcome has probability 1. Entropy is 0 bits.]),
  card([The branches split 50–50], [Two equally likely outcomes give 1 bit of entropy.]),
)

#v(0.4em)
This measure describes a distribution over a chosen observable#cite(label("shannon1948communication")).

== Entropy and Structure

#lead[Order in time can be invisible in aggregate counts]

#pair(
  card([Alternating], [L, R, L, R, …\ Each branch occurs half the time.]),
  card([Independent draws], [A fair coin chooses L or R at every step.]),
)

#v(0.4em)
Sample a random position. Both models give one bit of marginal entropy. In which one does the previous branch predict the next?

== Mutual Information

#lead[How much does one observation reduce uncertainty about another?]

#align(center)[$ I(X; Y) = H(Y) - H(Y | X) $]

- Let $X$ be the previous branch and $Y$ the next one.
- Alternation gives 1 bit of mutual information in a balanced sequence.
- Independent fair draws give 0 bits. Dependence alone does not establish a causal mechanism.

== Exercise: Remove the Trail Signal

#lead[What evidence would show that trail sensing drives branch selection?]

1. Choose a baseline that removes pheromone sensing while preserving the motion rules.
2. State which starting conditions and route lengths should be matched.
3. Select a metric and decide what constitutes an independent run.

#v(0.4em)
An example outcome is the fraction using the shorter branch after a fixed warm-up, compared across independent runs.

== What Explains the Pattern?

#lead[If traffic still concentrates without a trail signal, what else could explain it?]

- Identify the interaction that could produce the collective pattern.
- Change a parameter or remove a mechanism and compare trajectories.
- Choose measurements that distinguish the explanations.

#v(0.4em)
Next, change the network while keeping the local rule fixed.
