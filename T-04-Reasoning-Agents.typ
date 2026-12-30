#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "diagrams.typ": agent-environment
#import "themes/robotics-diagrams.typ": belval-map

#show: embodied-theme.with([Reasoning Agents], duration: 90)

#import "slide-components.typ": lead, caption, pair, card, code, artwork
#let pic = artwork.with("T-04")

#title-slide()

= Agents and Architectures

== Agents and their Environment (Part I)

#lead[An action changes the conditions of subsequent perception]

#agent-environment(height: 7cm)

#caption[The agent–environment loop#cite(label("russell2021aima")).]

== Agents and their Environment (Part II)

#lead[Perception and action selection as functions]

- *Perception* maps an environment state to a percept: $E arrow.r P$.
- *Action selection* can depend on percept history: $P^* arrow.r A$.
- Distinct states may produce the same percept. Earlier observations can disambiguate some of these states.

== Agent Actions

#lead[Applicability, effects and execution]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Preconditions], [The robot is at the door and the lock is disengaged.]),
  card([Expected effects], [The open command should make the passage accessible.]),
  card([Observed outcome], [A jam can leave the passage obstructed after the command.]),
)

#v(0.5em)
Belief revision after execution must take the observed outcome into account.

== Agent Environments

#lead[Three distinctions affect the architecture]

- *Observability* determines which aspects of the state the agent can perceive.
- *Determinism* concerns whether the current state and action uniquely determine the next state.
- *Dynamics* concerns changes that occur during deliberation.

#v(0.4em)
Chess and road driving place different demands on the agent#cite(label("russell2021aima")).

== Reactive Systems (Part I)

#lead[The interaction can continue for the lifetime of the system]

#pair(
  card([Functional view], [Compute a result from an input, then return it.]),
  card([Reactive-system view], [Continue interacting and respond while the response is still useful.]),
)

#v(0.5em)
“Reactive system” does not necessarily mean “memoryless agent”.

== Reactive Systems (Part II)

#lead[A purely reactive agent uses the current percept]

#align(center)[$ a_t = f(p_t) $]

Consider the rule “stop if the front sensor reports an obstacle”.

The same reading triggers the same action, whether the robot has just stopped or has been waiting for a minute#cite(label("wooldridge2009introduction")).

#v(0.35em)
Requesting a detour after a minute of waiting requires information about the past.

== Stateful Agents

#lead[Memory changes the action-selection problem]

#align(center)[$ i_(t+1) = "next"(i_t, p_t) quad a_t = "act"(i_(t+1)) $]

- Store the time at which the obstruction first appeared.
- Reset the timer when the passage clears.
- If the obstruction persists for a minute, request a detour.

#v(0.3em)
Two identical range readings now yield different actions depending on the elapsed time.

== Intelligent Agent Behaviour

#lead[Three complementary capabilities]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Reactivity], [Respond to relevant environmental changes.]),
  card([Proactiveness], [Take initiative towards objectives.]),
  card([Social ability], [Coordinate with other agents or humans.]),
)

#v(0.4em)
The same robot can react to an obstacle, initiate a search for a detour and communicate the obstruction to its peers#cite(label("wooldridge1995agents")).

= Intentional Systems

== The Intentional Stance (Part I)

#lead[Explain behaviour through beliefs and desires]

A driver chooses wet tyres because they *believe rain is approaching* and *want to maintain grip*.

- Beliefs describe the situation as the agent understands it.
- Desires describe outcomes the agent would like.
- Together, they help explain and predict a choice#cite(label("dennett1971intentional")).

== The Intentional Stance (Part II)

#lead[Agents can reason about other agents' attitudes]

#table(
  columns: (auto, 1fr), inset: 10pt, stroke: none,
  [*First order*], [A believes $p$.],
  [*Second order*], [A believes that B believes $p$.],
  [*Third order*], [A believes that B believes that A believes $p$.],
)

#v(0.4em)
These are modelling descriptions, not claims about consciousness.

== Mental States as an Abstraction

#lead[Describe what matters for deciding an action]

- *Epistemic state:* what the agent currently takes to be the case.
- *Motivational state:* what it would like to achieve.
- *Practical reasoning:* how those states guide action selection.

#v(0.4em)
A useful abstraction can support design and explanation without copying a human mind#cite(label("wooldridge2009introduction")).

== Epistemic and Practical Reasoning

#lead[A robot reports that the door is blocked]

#pair(
  card([Epistemic reasoning], [Assess the source and age of the report before revising the belief about the door.]),
  card([Practical reasoning], [Given that belief and a delivery deadline, choose between waiting and taking a detour.]),
)

#v(0.5em)
The same belief can justify different actions for agents with different objectives.

== Practical Reasoning

#lead[Deciding what to achieve and deciding how]

#pair(
  card([Deliberation], [Choose which available objectives to pursue.]),
  card([Means–ends reasoning], [Choose a course of action for the adopted objective.]),
)

#v(0.5em)
An *intention* connects that decision to subsequent action#cite(label("bratman1999intention")).

= Intentions and Plans

== Intentions (Part I)

#lead[A commitment organises future activity]

- It directs effort towards finding and executing a plan.
- It filters options that conflict with the adopted objective.
- It provides stability across successive decisions.

#v(0.4em)
Stability avoids reconsidering every choice from scratch#cite(label("bratman1999intention")).

== Intentions (Part II)

#lead[Desiring an outcome does not yet settle what to do]

#pair(
  card([Desires], [Several attractive outcomes may compete for time and resources.]),
  card([Intentions], [Selected commitments structure the activity the agent actually undertakes.]),
)

#v(0.5em)
A limited battery may prevent a robot from pursuing delivery and recharging in the same trip.

== Intentions (Part III)

#lead[Does the robot intend every consequence it can foresee?]

#belval-map(door: "blocked", detour: true, height: 5.5cm)

At B, the robot commits to the detour via A and D. Higher energy consumption is a foreseeable side effect.

#caption[Intentions need not extend to every consequence the agent believes will follow#cite(label("bratman1999intention")).]

== Means–Ends Reasoning

#lead[Relate an objective to actions and the current situation]

#pic("means-ends", "Beliefs, an intention and available actions inform the choice of a plan.", height: 8cm)

#caption[The three inputs of the means–ends architecture#cite(label("wooldridge2009introduction")).]

== Reasoning in a Changing World

#lead[The world need not wait for deliberation]

#pic("reasoning-time", "The environment can change between observing, planning and acting.", height: 7.5cm)

#caption[An intention or plan may become inappropriate before the first action is executed.]

== Bounded Practical Reasoning

#lead[Balance commitment with responsiveness]

- Reasoning consumes time and computational resources.
- Execute and observe incrementally instead of assuming the whole plan will succeed.
- Reconsider when relevant changes undermine the current commitment.

#v(0.4em)
The time spent deliberating contributes to the total cost of changing a plan.

= Belief, Desire and Intention

== The BDI Model (Part I)

#lead[Three kinds of internal representation]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Beliefs], [What the agent currently takes to be true.]),
  card([Desires], [Candidate outcomes it would like to achieve.]),
  card([Intentions], [The commitments it has selected to pursue.]),
)

#v(0.4em)
BDI makes practical reasoning explicit in the agent architecture#cite(label("rao1995bdi")).

== The BDI Model (Part II)

#lead[Belief revision under partial observability]

- Percepts and messages can update the belief base.
- Information can be incomplete or out of date.
- Belief revision changes the basis for subsequent decisions.

#v(0.4em)
A stored belief that a corridor is free does not guarantee that it remains free.

== The BDI Model (Part III)

#lead[Plans and events make the model operational]

#pair(
  card([Plan library], [Recipes describing how to respond or achieve objectives.]),
  card([Events], [Changes, messages or subgoals that make activity relevant.]),
)

#v(0.5em)
Many BDI implementations select and refine stored plans rather than planning from scratch#cite(label("bordini2007jason")).

== BDI Plans (Part I)

#lead[Three parts of a plan]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Trigger], [An event makes the plan relevant.]),
  card([Context], [A condition on the beliefs determines applicability.]),
  card([Body], [A sequence of actions and subgoals defines the attempt.]),
)

#v(0.4em)
Relevance and applicability are not the same test.

== BDI Plans (Part II)

#lead[Example: adopting a delivery plan]

- *Trigger:* a goal to deliver a parcel is adopted.
- *Context:* a route is known and the robot has enough battery.
- *Body:* navigate to the destination, then drop the parcel.

#v(0.5em)
The body can introduce subgoals whose execution expands the current intention.

== The BDI Control Cycle (Part I)

#lead[From information to options to commitments]

#pic("bdi-cycle", "Belief revision, option generation, commitment and feedback after action.", height: 8cm)

#caption[Compact view of belief revision, option generation and filtering#cite(label("rao1995bdi")).]

== The BDI Control Cycle (Part II)

#lead[One cycle, three phases]

#code[
#raw("# Observe and update\np = perceive(); B = revise(B, p)\n\n# Deliberate and prepare\nD = options(B, I); I = filter(B, D, I)\nplan = select_plan(B, I)\n\n# Act and continue\nexecute_next_step(plan); collect_events()", block: true)
]

#caption[Conceptual pseudocode: current intentions participate in the next decision.]

== Reconsidering Intentions

#lead[Commitment persists until there are grounds for revision]

- Drop an intention that has succeeded.
- Drop or revise one that is no longer achievable.
- Consider relevant new opportunities without endlessly restarting deliberation.

#v(0.4em)
A blocked door invalidates the plan through B. Should the robot also drop its intention to deliver the parcel?#cite(label("rao1995bdi"))

== BDI: Model and Implementation

#lead[From a theory of agency to an executable interpreter]

- The intentional stance provides an explanatory viewpoint.
- A BDI architecture organises state, plans and control.
- Platforms such as Jason provide programming mechanisms for that organisation#cite(label("bordini2007jason")).

#v(0.4em)
An implementation specifies when to suspend an intention, resume it or discard it after a failure.

== From Reasoning Agents to Computational Logic

#lead[Justifying a change of route]

- Represent the available connections and the robot’s beliefs about them.
- Make the conditions for traversing each connection explicit.
- Use those conditions to derive the set of feasible routes.

#v(0.45em)
The fact that B–C is blocked rules out one connection. Proving that C is unreachable would require excluding every alternative path.
