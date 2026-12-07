#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card

#show: embodied-theme.with([Complex Networks], duration: 35)

// Core for a shared CSS meeting: modelling, the two topology slides, clustering,
// the shortcut comparison and the exercise. Other sections extend the lesson.
#let plot(name, alt, width: 75%) = align(center,
  image("images/T-14/" + name + ".svg", width: width, alt: alt),
)

#title-slide()

= Topology as a Model

== Who Hears About the Blocked Door?

#lead[R07 detects the obstruction at Belval and sends a warning]

- Each node now represents a robot.
- An undirected edge means both robots can exchange a message in one round.
- A robot that receives the warning forwards it to its neighbours in the next round.

#v(0.4em)
The route graph in Planning linked waypoints. This graph models who can communicate during the warning.

== Same Local Rule, Different Topology (Part I)

#lead[A warning is forwarded across one link per round]

#plot("same-rule", "A six-node path and a six-node star with the same five edges, with an endpoint as the source in both", width: 90%)

#caption[In each connected graph, five links join six robots. Orange marks the source.]

== Same Local Rule, Different Topology (Part II)

#lead[Which robot receives the last warning, and when?]

#lesson-table((1.45fr, 1fr, 1fr, 1fr),
  table.header([Topology], [Links], [Last arrival], [Key intermediary]),
  [Path], [5], [5 rounds], [Interior nodes],
  [Star], [5], [2 rounds], [Hub],
)

#v(0.5em)
Each informed robot forwards the warning in the next round. Assume synchronous rounds and reliable links.

== Degree and Hubs

#lead[Degree counts links incident on a node]

- Path endpoints have degree 1 and interior nodes have degree 2.
- The star has one degree-5 hub and five degree-1 leaves.
- A degree distribution describes how connectivity is spread across the graph.

#v(0.4em)
Both examples have mean degree $2 times 5 / 6$. Only the star concentrates all forwarding through one node.

== Clustering

#lead[How often are a node's neighbours linked to one another?]

#plot("clustering", "Node A has three neighbours with one edge among the three possible neighbour pairs", width: 44%)

#caption[At A, three neighbour pairs are possible and one is linked. The local clustering coefficient is $1/3$.]

= Network Models

== Random Graphs

#lead[Use a baseline with a clear sampling procedure]

- In $G(n,p)$, each of the $n(n-1)/2$ potential undirected edges is included independently with probability $p$.
- Expected degree is $(n-1)p$. Individual realisations differ.
- Sample many graphs and compare the metric of interest to the resulting distribution#cite(label("gilbert1959random")).

== Small Worlds (Part I)

#lead[Local clusters and short paths can coexist]

#plot("shortcuts", "A ring lattice and the same lattice with three edges rewired into shortcuts", width: 88%)

#caption[Same node and edge counts. The coloured links replace three local edges with longer-range connections.]

== Small Worlds (Part II)

#lead[Compare a regular lattice, a rewired graph and a random baseline]

- Measure clustering and mean shortest-path length.
- A few shortcuts can shorten paths while much local clustering survives.
- Compare with random graphs of similar size and density#cite(label("watts1998smallworld")).

#v(0.4em)
Specify how you handle unreachable pairs when graphs can be disconnected.

== Preferential Attachment

#lead[Existing links can make a node more likely to receive new ones]

- Add nodes over time.
- Give nodes with higher degree a higher probability of receiving a new edge.
- The Barabási–Albert model combines growth and preferential attachment#cite(label("barabasi1999scaling")).

== Recognising a Heavy Tail

#lead[A few hubs are a clue. A power law is a statistical claim.]

- Compare candidate distributions on a clearly specified degree range.
- Check whether a fitted model explains the observed tail.
- A short straight-looking segment on log–log axes is insufficient evidence#cite(label("broido2019scalefree")).

= Dynamics on Networks

== Diffusion and Failure

#lead[Fast dissemination and resilience can compete]

#pair(
  card([Diffusion], [A highly connected relay may reduce delivery time in ordinary operation.]),
  card([Failure], [Removing that relay can disconnect many receivers in a hub-dependent design.]),
)

#v(0.5em)
Compare random failures with removal of the highest-degree nodes. Specify what counts as connected and operational.

== Who Is a Starling’s Neighbour?

#lead[As a flock spreads out, two models predict different neighbours]

#plot("flock-neighbours", "Two flocks with the same birds. Six birds fall within the circle on the left and two on the right. The six nearest stay the same.", width: 83%)

#caption[Count neighbours inside the circle, then find the six nearest to the orange bird. The spacing doubles.]

#v(0.4em)
Field reconstructions of starling flocks supported about six to seven interacting neighbours on average#cite(label("ballerini2008flock")). Which rule matches a robot radio with a fixed range?

== Multiple Relations

#lead[A single team can have several network layers]

#pair(
  card([Communication layer], [Who can receive a message from whom?]),
  card([Mobility layer], [Which robots can block one another at shared passages?]),
)

#v(0.5em)
Model each relation separately when the distinction matters for prediction.

== Exercise: When a Relay Goes Offline

#lead[Use the graphs from the warning example. The orange source remains online.]

1. On the path, remove the third robot from the source end. On the star, remove the hub.
2. In each graph, count the reachable robots among the five still online, including the source.
3. Add a link before the failure. Which receivers can it recover?

== Debrief: Delivery Time and Reachability

#lead[Compare the same sender before and after losing a relay]

#lesson-table((1fr, 1.3fr, 1.5fr),
  table.header([Topology], [No failure], [After the specified failure]),
  [Path], [5 rounds to reach all], [2 of 5 online robots reached],
  [Star], [2 rounds to reach all], [1 of 5 online robots reached],
)

#v(0.45em)
On the path, a link from the second to the fourth robot bridges the gap. In the star, one link between the source and another leaf recovers one receiver.

== Designing the Communication Network

#lead[Separate the local rule from the pattern of connections]

- Represent relationships at the scale relevant to your question.
- Use matched baselines to study which structural properties matter.
- Test the same dynamics on alternative topologies.
