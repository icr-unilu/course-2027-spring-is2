#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card
#import "themes/robotics-diagrams.typ": belval-map, rrt-step, exploration-map, pose-comparison

#show: embodied-theme.with([Navigation and Search], duration: 90)

#let search = json("data/examples.json").search

#let bayes = json("data/examples.json").bayes

#title-slide()

= From a Destination to a Route

== Navigation Tasks

#lesson-table((1.45fr, 2.65fr),
  table.header([Problem], [Required result]),
  [Localisation], [An estimate of the pose in the map reference frame],
  [Target search], [The location of a previously unmapped drop-off point],
  [Route planning], [A sequence of corridors connecting the start and goal],
  [Motion planning and control], [A feasible trajectory and commands to follow it],
)

#v(0.45em)
A newly closed corridor can invalidate the route while leaving both the estimated pose and the goal unchanged#cite(label("roli2019navigation")).

== Localisation and Drift

#pair(
  card([Predict from motion], [Wheel encoders estimate how far the robot moved and turned. Wheel slip can accumulate as pose error.]),
  card([Correct from observations], [Match a landmark or a range scan against the map to refine the estimate.]),
)

#v(0.5em)
Two similar junctions can match the same observation. A history of measurements may help distinguish them.

== Path Integration in Desert Ants

After training _Cataglyphis fortis_ on a 10 m route, the researchers altered leg length for the first return trip#cite(label("wittlinger2006odometer")).

#align(center, image("images/T-09/ant-odometer.svg", width: 79%,
  alt: "Median search centres measured from the feeder. Shortened legs 5.75 m, unmodified legs 10.20 m, extended legs 15.30 m."))

#caption[Median search centres for 25 ants per group. Shorter strides shift the search towards the feeder, longer strides beyond the trained distance.]

== Representing the Robot's Pose

#pose-comparison()

#caption[Both robots have the same position $(x,y)$ at the waypoint. Their headings $theta$ differ, so the feasible next motions may differ.]

== Exercise: An Ambiguous Junction

#lead[The robot could be at B or D. A door-shaped feature appears in its scan]

#lesson-table((2.15fr, 1fr, 1fr),
  table.header([Quantity], [B], [D]),
  [Probability before scan], [0.60], [0.40],
  [Probability of detecting the feature there], [0.80], [0.20],
)

#v(0.4em)
1. Treat B and D as the only candidates. Multiply each prior by its likelihood and normalise.
2. Explain how the estimate changes if the same feature occurs equally often at both junctions.

== Debrief: An Ambiguous Junction

#lead[Bayesian localisation updates the odds of B relative to D]

#align(center)[$ w_B = 0.60 times 0.80 = #bayes.b quad w_D = 0.40 times 0.20 = #bayes.d $]
#align(center)[$ P(B | "feature") = #bayes.b / #bayes.total = #bayes.nb/#bayes.den quad P(D | "feature") = #bayes.nd/#bayes.den $]

The likelihood ratio of $4$ changes the odds from $3:2$ to $6:1$. Equal likelihoods would have left the prior unchanged.

== When the Map Is Also Unknown

#lead[Simultaneous Localisation and Mapping (SLAM) estimates the robot's trajectory and a map together]

- Motion estimates are needed to place new observations in the map.
- Observations of known features can correct the estimated positions.
- Recognising a previously visited place can constrain the trajectory. This is *loop closure*.

#v(0.45em)
Matching observations to the correct location or feature is part of the problem#cite(label("durrant2006slam")).

= Comparing Graph Search Strategies

== Belval as a Graph Search Problem

#belval-map(height: 6.6cm, door: "open")

#caption[Each edge is bidirectional. The labels give costs, in the same units as the heuristic. The objective is to minimise cost from A to C.]

== One Waypoint, Several Candidate Paths

#pair(
  card([State], [C appears once in the route graph. Paths to C can arrive via B or via D.]),
  card([Search node], [A search node records a state, its predecessor and the cost of the path used to reach it.]),
)

#v(0.5em)
The route graph contains cycles. A search that repeatedly generates A → B → A can waste work. Tracking explored states lets the search reuse what it already knows.

== The Frontier Determines the Search Order

#lesson-table((1.6fr, 2.25fr, 1.55fr),
  table.header([Strategy], [Next node selected], [Information used]),
  [Breadth-first (BFS)], [Shallowest first, using a queue], [Depth],
  [Depth-first (DFS)], [Most recently added first, using a stack], [Expansion order],
  [Uniform-cost (UCS)], [Smallest $g(n)$], [Cost so far],
  [Greedy best-first], [Smallest $h(n)$], [Estimated cost to go],
  [A\*], [Smallest $g(n)+h(n)$], [Both costs],
)

#v(0.4em)
Different paths can reach the same state. Cost-based search must retain the cheaper route#cite(label("russell2021aima")).

== Completeness and Optimality

- *Completeness* guarantees that the algorithm will find a route if one exists.
- *Optimality* guarantees that the returned route minimises the stated cost.
- For uniform-cost search and A\*, test the goal when removing a node from the frontier.

#v(0.45em)
Breadth-first search finds a route with the fewest moves. This also minimises cost when every move has the same positive cost#cite(label("russell2021aima")).

== Exercise: Graph Search at Belval

#grid(columns: (1fr, 1fr), gutter: 0.8cm, align: horizon,
  [
    #belval-map(door: "open", height: 4.25cm)
    #lesson-table((1fr, 1fr, 1fr, 1fr, 1fr),
      table.header([$n$], [A], [B], [C], [D]),
      [$h(n)$], ..search.h,
    )
  ],
  [
    #lead[Search from A to C]

    Try BFS, DFS and uniform-cost search, or compare greedy best-first with A\*.

    For BFS and DFS, visit D before B. At D, visit C before returning to A.
  ],
)

#v(0.4em)
Record the frontier after each expansion. Stop when you remove C and report the path and its total cost.

== The Same Graph, Different Outcomes

#lesson-table((1.6fr, 1.55fr, 1.35fr, 0.55fr),
  table.header([Strategy], [Nodes selected], [Returned route], [Cost]),
  ..search.results.flatten(),
)

#v(0.45em)
Both routes have two moves. Breadth-first search minimises the number of moves. In this example the cheaper route goes through B.

== A\* in the Belval Example

#lesson-table((1.25fr, 1.95fr, 1.9fr),
  table.header([Expanded], [Frontier after expansion], [Priority values]),
  ..search.trace.flatten(),
)

#v(0.48em)
With the same heuristic, greedy best-first selects D first because $h(D)<h(B)$. It ignores the cost already incurred on the way to D.

== Choosing an A\* Heuristic

#lead[A lower bound on the remaining cost can be obtained by relaxing constraints]

- An *admissible* heuristic never exceeds the true remaining cost.
- A *consistent* heuristic satisfies $h(n) <= c(n,n') + h(n')$ for each edge and is zero at the goal.
- With distance costs, straight-line distance is consistent when each edge covers at least that distance.

#v(0.45em)
For time costs, divide straight-line distance by maximum speed to obtain a lower bound#cite(label("russell2021aima")).

= Beyond the Route Graph

== A Route Still Needs Feasible Motion

#pair(
  card([Route], [“Go through B” selects a waypoint. Each edge is an abstract connection.]),
  card([Motion], [The path must keep the robot clear of obstacles and account for its body, heading and steering limits.]),
)

#v(0.5em)
A path that fits a small robot through a corner may be infeasible for the same robot when loaded#cite(label("lavalle2006planning")).

== Exercise: Clearance in a Doorway

#lead[A robot of radius 0.24 m approaches a 0.60 m opening]

- Keep a clearance of $0.08$ m to each wall.
- Compute the minimum width. Repeat for a clearance of $0.05$ m per side.

#v(0.5em)
For a disk on a flat floor, plan for its centre by enlarging obstacles by the robot's radius plus the clearance. This defines forbidden positions for the centre#cite(label("lavalle2006planning")).

== From a Floor Map to a Motion Search Space

#pair(
  card([Grid], [Represent free positions as cells. Choose neighbour moves and check that the transition between cells has clearance.]),
  card([Continuous space], [Represent poses with continuous coordinates. A sampling-based planner can propose poses and connect them with feasible motions.]),
)

#v(0.5em)
Smaller cells capture narrower passages and increase the number of states. Robots with steering constraints may also need heading in the state.

== Planning in Continuous Space With an RRT

#rrt-step(height: 6.6cm)

#caption[A Rapidly-exploring Random Tree (RRT) samples a configuration, then extends from the nearest tree vertex toward it. Add the solid orange segment if it passes the motion checks#cite(label("lavalle2006planning")).]

= Navigating With an Incomplete Map

== Goals and Stopping Conditions

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.55cm, align: top,
  card([Known destination], [Plan to the mapped drop-off point and monitor route execution.]),
  card([Unknown target], [Explore areas that may contain the target. Stop when the target is confirmed.]),
  card([Coverage], [Visit the reachable area specified by the task. Track which parts have already been covered.]),
)

#v(0.45em)
The arrival of a new scan can change the map, the set of candidate targets and the area still to cover.

== Exploring a Partly Known Floor

#exploration-map()

#caption[R marks the robot. A and B are examples of frontiers where known free space meets unexplored space#cite(label("yamauchi1997frontier")).]

== Exercise: Frontier Selection

#exploration-map(height: 6.05cm)

1. Count horizontal and vertical moves from R to A and B through free cells.
2. State what extra information would justify travelling further to A.
3. Give an observation that would make the other frontier preferable.

== From a Route to a Controller

#lead[Route feasibility depends on the state estimate, the body and the current map]

- Localise the robot and choose a representation that captures the relevant constraints.
- Check clearance along the route. In the doorway exercise, the required widths are #search.widths.first() m and #search.widths.last() m.
- Balance travel against expected information gain. On the grid, A is #search.moves.first() moves away and B is #search.moves.last() moves away.
