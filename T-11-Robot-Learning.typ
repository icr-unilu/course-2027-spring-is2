#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": belval-map, delivery-episode

#show: embodied-theme.with([Robot Learning])

#let learning = json("data/examples.json").learning

#title-slide()

= Learning in Robotics

== Learning Within the Control Loop

#agent-environment(height: 6.7cm)

#caption[A failed docking attempt may originate in object recognition, the model of the robot’s motion or the policy that selected the approach.]

== Learning Perception, Dynamics and Policies

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Perception], [Recognise the dock from camera images.]),
  card([Dynamics], [Predict how the robot moves on different floors for a given command.]),
  card([Policy], [Select a docking or navigation action from the current input.]),
)

#v(0.5em)
The same robot can combine learned and hand-designed components#cite(label("kober2013robotics")).

== Sources of Supervision

#lesson-table((1.35fr, 1.85fr, 2.05fr),
  table.header([Learning approach], [Available signal], [Example]),
  [Supervised learning], [Target labels or values], [Detect the dock in labelled images],
  [Unsupervised learning], [Observations without target labels], [Group recurring sensing patterns],
  [Reinforcement learning], [Rewards for actions and outcomes], [Improve a policy for reaching and docking at C],
)

#v(0.4em)
Demonstrations can also provide labelled actions for learning a policy.

== Imitation From Demonstrations

#pair(
  card([Behaviour cloning], [Record observations and commands from a demonstrator. Train a policy to predict the demonstrated command.]),
  card([Distribution shift], [Small errors can take the robot to situations the demonstrator rarely visited. Further examples can cover recovery.]),
)

#v(0.55em)
In DAgger, the learner visits states under its own policy and an expert labels actions in those states. This adds recovery examples to the training set#cite(label("ross2011imitation")).

= Reinforcement Learning

== Decisions at Belval

#belval-map(door: "open", height: 5.7cm)

#caption[Both routes from A to C require two moves. Their travel costs, given by the edge labels, differ.]

== An Episodic Decision Model

#lead[One episode ends when the delivery robot docks]

- At waypoint $s$, choose action $a$ from the legal moves. At C the robot can also dock.
- *Transition* $P(s' | s,a)$: probability of the next state.
- *Reward* $r$: scalar feedback observed after the action.

#v(0.4em)
In a *Markov decision process (MDP)*, the current state and action determine the distribution of the next state and reward#cite(label("sutton2018reinforcement")).

== State and Observation on the Real Robot

#pair(
  card([In the toy model], [The waypoint is fully observed. We assume it is enough to predict outcomes given each action.]),
  card([On the robot], [A sensor snapshot can be compatible with several poses, speeds or door conditions. Estimation can use observation history.]),
)

#v(0.5em)
If the door can close, is the waypoint alone still a Markov state?

== Policy, Reward and Return

#lead[The reward specifies which outcomes contribute to the objective]

- A deterministic policy $pi(s)$ chooses an action. A stochastic policy assigns probabilities to actions.
- The toy robot receives $-0.1$ per move and $+1$ for successful docking. Successful docking ends the episode.
- The discount factor $gamma$ controls how strongly later rewards contribute to return.

#align(center)[$ G_t = r_(t+1) + gamma r_(t+2) + gamma^2 r_(t+3) + dots $]

== A Delivery Episode

#delivery-episode()

#caption[At $gamma = 0.9$, either route gives $G_0 = -0.1 - 0.9 times 0.1 + 0.9^2 times 1 = #learning.ret$. A fixed penalty per move makes the routes indistinguishable by return.]

== The Action-Value Function

#align(center)[$ Q^pi (s,a) = EE[G_t | S_t=s, A_t=a] $]

- Start in state $s$ and take action $a$.
- Follow policy $pi$ for the subsequent decisions.
- The expected return depends on both the action and what happens afterwards.

#v(0.45em)
A greedy policy maximises its current estimate of $Q$. It is optimal if those estimates equal $Q^*$#cite(label("sutton2018reinforcement")).

= Learning From Experience

== The Q-Learning Update

#lead[Update the value of the action just taken from a sampled transition]

#align(center)[$ y = r + gamma max_(a') Q(s',a') $]

#align(center)[$ Q(s,a) <- Q(s,a) + alpha (y - Q(s,a)) $]

- $alpha$ is the learning rate.
- The maximum ranges over actions available at $s'$.
- For a terminal transition, use $y=r$.

#caption[Tabular Q-learning uses the observed reward and next state without requiring an explicit transition model#cite(label("sutton2018reinforcement")).]

== Exercise: Update the Move from B to C

#lead[The robot moves to C and has yet to dock]

#lesson-table((2.4fr, 1fr),
  table.header([Quantity], [Value]),
  [$Q("B", "move to C")$ before the update], [0.20],
  [Reward for the move], [$-0.10$],
  [Best current estimate at C], [0.80],
  [Learning rate $alpha$ and discount $gamma$], [0.50 and 0.90],
)

#v(0.4em)
Compute the target and the updated action value. How would the target change on a successful docking transition?

== Worked Update and Exploration

#align(center)[$ y = -0.10 + 0.90 times 0.80 = #learning.target $]

#align(center)[$ Q_"new" = 0.20 + 0.50 times (#learning.target - 0.20) = #learning.q $]

For successful docking, the target is $y=+1$.

- *Exploit:* choose an action with the highest current value.
- *Explore:* sometimes try a different available action to gather evidence.
- In simulation, an $epsilon$-greedy strategy chooses a random legal action with probability $epsilon$, and a greedy action otherwise.

= Evaluation and Transfer

== Generalisation and Transfer

#lead[Evaluate the policy on a circuit excluded from training]

#grid(columns: (1fr, 1fr), column-gutter: 0.8cm, row-gutter: 0.42em, align: center,
  [*Training circuit*], [*Test circuit*],
  image("images/T-11/circuit-learning.png", height: 4.6cm, width: 100%, fit: "contain",
    alt: "An ARGoS foot-bot in an arena with a regular black track"),
  image("images/T-11/circuit-test.png", height: 4.6cm, width: 100%, fit: "contain",
    alt: "The test track has irregular hand-drawn bends"),
)

#caption[Matteo Magnini, _Q-learning in Lua_, 2020, figs. 1–2. Both arenas are simulated in ARGoS.]

*Domain randomisation* varies training conditions#cite(label("tobin2017randomization")). Transfer to hardware also depends on effects such as wheel slip and sensor latency.

== Evaluating a Learned Controller

#lead[Compare progress along the track and exposure to obstacles separately]

In ARGoS3 Lab 03, freeze the learned Q-table. Run it and the hand-coded controller from the same starting poses.

- Compare distance travelled and the fraction of ticks with a blocked front.
- Repeat training with different seeds. Reserve unseen poses for evaluation.

#v(0.35em)
A high proximity reading is evidence of a nearby obstacle. Counting collisions requires a contact signal or a geometric test in the simulator.

== Planning, Control and Learning at Belval

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Plan], [Select a route and the operations needed to deliver the parcel.]),
  card([Control], [Execute the route and respond to what happens in the corridor.]),
  card([Learn], [Improve components such as dock perception or the docking policy from experience.]),
)

#v(0.5em)
With a reward proportional to the negative edge cost, the two routes to C produce different returns even though they have the same number of moves.
