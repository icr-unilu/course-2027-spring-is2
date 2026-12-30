#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, code
#import "themes/robotics-diagrams.typ": belval-map, door-action

#show: embodied-theme.with([Planning])

#let search = json("data/examples.json").search

#title-slide()

= Classical Planning

== The Delivery Goal

#belval-map()

#caption[The robot starts at A carrying a parcel. It must leave the parcel at C.]

== State, Actions and Goal

#lead[Reaching C with the parcel still on board leaves the goal unsatisfied]

- *Initial state:* facts at the start, including location and door status.
- *Actions:* choices available in a state, with specified effects and optionally costs.
- *Goal:* a condition on the final state, such as #raw("Delivered(parcel, C)").

#v(0.35em)
A plan is valid when every step is applicable and the final state satisfies the goal#cite(label("omicini2025planning")).

== Assumptions of Classical Planning

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Known initial state], [The model identifies the relevant facts at the start.]),
  card([Deterministic effects], [Each applicable action has a single successor state in the model.]),
  card([Static between actions], [The model has no external changes between steps.]),
)

#v(0.55em)
Another robot closing the door between two actions introduces an *exogenous event*. The predicted state may then differ from the actual state#cite(label("russell2021aima")).

== Three Levels of Planning

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Task planning], [Choose operations such as open a door, move or drop a parcel.]),
  card([Route planning], [Choose a sequence of connected waypoints on a map.]),
  card([Motion planning], [Find a feasible path or trajectory for the robot's body.]),
)

#v(0.55em)
A single task-level action such as “go to C” may require a sequence of waypoints and a collision-free trajectory through each corridor#cite(label("lavalle2006planning")).

= Planning as Search

== A Route Is a Path in a Graph

#lead[Assume the door is open and each corridor can be traversed both ways]

#belval-map(door: "open")

#caption[Nodes are waypoints. Edge labels specify traversal costs. The layout is schematic.]

== Uniform-Cost Search and A\*

#pair(
  card([Uniform-cost search], [Select a frontier node with the smallest known path cost $g(n)$ from the start.]),
  card([A\*], [Select a frontier node with the smallest $f(n)=g(n)+h(n)$, where $h(n)$ estimates remaining cost.]),
)

#v(0.5em)
A consistent heuristic satisfies $h(n) <= c(n,n') + h(n')$ and $h("goal")=0$. With nonnegative costs and proper duplicate handling, A\* graph search on this finite graph finds a least-cost route#cite(label("russell2021aima")).

== Trace A\* from A to C

#lead[A\* orders the frontier by $f(n) = g(n) + h(n)$]

#lesson-table((1.7fr, 1fr, 1fr, 1fr),
  table.header([Frontier], [$g$], [$h$], [$f$]),
  ..search.first.flatten(),
)

#v(0.4em)
Expanding B puts C on the frontier with $g=4$ and $h=0$. A\* selects C before D. Greedy best-first search would have selected D from A, since $h(D) < h(B)$.

= Symbolic Action Models

== When a Waypoint Is No Longer Enough

#lead[At B, the robot may face an open door or a closed door]

#pair(
  card([Route graph], [If the door's condition is fixed, include or remove the edge accordingly.]),
  card([Task state], [If the robot can open the door, include its status in the state and model the operation that changes it.]),
)

#v(0.45em)
At the same waypoint B, #raw("MoveBC") may be applicable in one state and impossible in another.

== STRIPS: Preconditions and Effects

#lead[The Stanford Research Institute Problem Solver represents actions with logical facts]

- *Preconditions* list the facts required before an action can run.
- *Add effects* introduce facts and *delete effects* remove facts.
- Facts outside the effect lists persist in the model.

#align(center)[$ s' = (s backslash "Del"(a)) union "Add"(a) $]

#caption[For a state represented as a set of true ground facts, with positive preconditions#cite(label("fikes1971strips")).]

== One Action Changes the State

#door-action()

#caption[Opening the door removes `ClosedBC` and adds `PassableBC`. The robot stays at B and keeps carrying the parcel.]

== Three Operators for Parcel Delivery

#lesson-table((1.1fr, 1.9fr, 1.5fr, 1.25fr),
  table.header([Action], [Preconditions], [Add], [Delete]),
  [#raw("OpenDoor")], [#raw("At(B), ClosedBC")], [#raw("PassableBC")], [#raw("ClosedBC")],
  [#raw("MoveBC")], [#raw("At(B), PassableBC")], [#raw("At(C)")], [#raw("At(B)")],
  [#raw("Drop")], [#raw("At(C), Carrying")], [#raw("Delivered")], [#raw("Carrying")],
)

#v(0.45em)
These are grounded actions for the Belval instance. #raw("Delivered") abbreviates #raw("Delivered(parcel, C)").

== Exercise: Trace the State

#lead[MoveAB takes the robot from A to B and leaves the door closed]

#code[#raw("Initial: {At(A), Carrying, ClosedBC}\nGoal:    {Delivered}", block: true)]

1. Write down the facts that hold after #raw("MoveAB").
2. Identify the missing precondition of #raw("MoveBC") and an action that establishes it.
3. Find a valid plan via the door and write the facts after #raw("Drop").

#caption[Check your trace: the final state contains At(C), PassableBC and Delivered.]

== Reading a PDDL Action

#lead[One action schema describes moves between many pairs of waypoints]

#code[#raw("(:action move\n :parameters (?from ?to)\n :precondition (and (at ?from) (passable ?from ?to))\n :effect (and (not (at ?from)) (at ?to)))", block: true)]

In the Planning Domain Definition Language, the domain defines the action schema. The problem supplies the objects, initial facts and goal#cite(label("mcdermott1998pddl")).

== Try It: A Route Query in tuProlog

#lead[Find a two-hop route from A to C using the current passability facts]

#code[#raw("passable(a,b).\npassable(b,c).\npassable(a,d).\npassable(d,c).\nvia(Mid) :- passable(a,Mid), passable(Mid,c).", block: true)]

In the #link("https://tuprolog.github.io/2p-kt/web-ide/")[*tuProlog Web IDE*], run #raw("via(Mid).") for all answers. Remove #raw("passable(b,c).") and run it again.

#caption[#link("https://github.com/tuProlog")[tuProlog projects] · #link("https://github.com/tuProlog/2p-kt")[2P-Kt engine]]

= Executing a Plan

== Replanning With a Blocked Corridor

#lead[The robot is at B. The blockage cannot be cleared by opening the door]

#belval-map(door: "blocked")

#caption[The robot discovers the blockage at B. How much does that late discovery cost compared with knowing about it at A?]

== Replanning After a Late Warning

#lead[The starting point for replanning is B]

#belval-map(door: "blocked", detour: true, height: 5.65cm)

Removing B–C leaves a route from B via A and D with cost *#search.returning*.

#v(0.25em)
The total cost is *#search.late*, compared with *#search.early* if the blockage is known at A.

== Plans, Replanning and Policies

#lesson-table((1fr, 2.15fr, 2.1fr),
  table.header([Approach], [Decision made in advance], [At execution]),
  [Fixed sequence], [Choose the actions in order], [Follow the sequence under its assumptions],
  [Replanning], [Find a plan for the currently known state], [Compute a new plan when assumptions fail],
  [Conditional plan / policy], [Specify choices for alternative observations or states], [Choose the branch or action supported by the current information],
)

#v(0.4em)
A closed-loop motion controller still executes each movement.

== Planning Decisions at Belval

- Formulate the goal as delivered cargo, and represent the relevant state.
- Search the route graph and model door operations that change access.
- Check outcomes during execution and update the plan when the world changes.
