#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, artwork

#show: embodied-theme.with([Complex Networks], duration: 35)

// Core for a shared CSS meeting: modelling, the two topology slides, clustering,
// the shortcut comparison and the exercise. Other sections extend the lesson.
#let plot = artwork.with("T-14")

#let (path, star) = json("data/examples.json").fleet

#title-slide()

= Topology as a Model

== Communication as a Graph

#lead[R07 detects the obstruction at Belval and sends a warning]

- Each node now represents a robot.
- An undirected edge means both robots can exchange a message in one round.
- A robot that receives the warning forwards it to its neighbours in the next round.

#v(0.4em)
Radio range determines which robots can exchange messages. Physical access determines which waypoints a robot can reach. The two graphs can change independently.

== Same Local Rule, Different Topology (Part I)

#lead[A warning is forwarded across one link per round]

#plot("same-rule", "A six-node path and a six-node star with the same five edges, with an endpoint as the source in both", width: 90%)

#caption[In each connected graph, five links join six robots. Orange marks the source.]

== Same Local Rule, Different Topology (Part II)

#lead[The last arrival time equals the largest shortest-path distance from the source]

#lesson-table((1.45fr, 1fr, 1fr, 1fr),
  table.header([Topology], [Links], [Last arrival], [Key intermediary]),
  [Path], [#path.links], [#path.rounds rounds], [Interior nodes],
  [Star], [#star.links], [#star.rounds rounds], [Hub],
)

#v(0.5em)
Each informed robot forwards the warning in the next round. Assume synchronous rounds and reliable links.

== Degree and Hubs

#lead[Degree counts links incident on a node]

- Path endpoints have degree 1 and interior nodes have degree 2.
- The star has one degree-5 hub and five degree-1 leaves.
- A degree distribution describes how connectivity is spread across the graph.

#v(0.4em)
Both graphs have mean degree $2 times 5 / 6 = 5/3$. Their degree sequences differ, as does the effect of removing a high-degree node.

== Clustering

#lead[Local clustering is the fraction of possible links present among a node’s neighbours]

#plot("clustering", "Node A has three neighbours with one edge among the three possible neighbour pairs", width: 62%)

#caption[At A, three neighbour pairs are possible and one is linked. The local clustering coefficient is $1/3$.]

= Network Models

== Random Graphs

#lead[In the Gilbert model, the number of edges is a random variable]

- In $G(n,p)$, each of the $n(n-1)/2$ potential undirected edges is included independently with probability $p$.
- Expected degree is $(n-1)p$. Individual realisations differ.
- With six robots and $p=1/3$, the edge count follows a binomial distribution with 15 trials and mean 5#cite(label("gilbert1959random")).

== Small Worlds (Part I)

#lead[Local clusters and short paths can coexist]

#plot("shortcuts", "A ring lattice and the same lattice with three edges rewired into shortcuts", width: 88%)

#caption[Each graph has 20 vertices and 40 edges. Replacing three local links by shortcuts reduces the average distance between vertices.]

== Small Worlds (Part II)

#lead[Compare a regular lattice, a rewired graph and a random baseline]

- Measure clustering and mean shortest-path length.
- A few shortcuts can shorten paths while much local clustering survives.
- Compare with random graphs of similar size and density#cite(label("watts1998smallworld")).

#v(0.4em)
Specify how you handle unreachable pairs when graphs can be disconnected.

== Preferential Attachment

#lead[In preferential attachment, highly connected vertices attract more links]

- Each arriving node attaches to existing nodes.
- If the chance of receiving the first new edge is proportional to degree, a node of degree 6 is three times as likely to receive it as one of degree 2.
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

== Metric and Topological Neighbourhoods

#lead[As a flock spreads out, two models predict different neighbours]

#plot("flock-neighbours", "Two flocks with the same birds. Six birds fall within the circle on the left and two on the right. The six nearest stay the same.", width: 83%)

#caption[Doubling the distances reduces the number of neighbours within a fixed radius from six to two. The six nearest neighbours retain their rank.]

#v(0.4em)
Field reconstructions of starling flocks suggest an interaction with about six to seven neighbours on average#cite(label("ballerini2008flock")).

== Multiple Relations

#lead[A single team can have several network layers]

#pair(
  card([Communication layer], [An edge represents a direct radio link between robots.]),
  card([Mobility layer], [An edge connects robots whose routes compete for the same passage.]),
)

#v(0.5em)
Adding a radio relay changes the communication graph while leaving competition for the doorway unchanged.

== Exercise: When a Relay Goes Offline

#lead[The orange source stays online. One relay fails.]

#plot("same-rule", "In the path, the source is at the left. In the star it is a leaf.", width: 68%)

1. Remove the third robot from the left on the path and the hub in the star.
2. Count reachable robots among the five still online, including the source.
3. Where would one extra link recover the most receivers?

== Debrief: Delivery Time and Reachability

#lead[Compare the same sender before and after losing a relay]

#lesson-table((1fr, 1.3fr, 1.5fr),
  table.header([Topology], [No failure], [After the specified failure]),
  [Path], [#path.rounds rounds to reach all], [#path.reached of #path.online online robots reached],
  [Star], [#star.rounds rounds to reach all], [#star.reached of #star.online online robots reached],
)

#v(0.45em)
On the path, a link from the second to the fourth robot bridges the gap. In the star, one link between the source and another leaf recovers one receiver.

== Designing the Communication Network

#lead[The choice of topology depends on delivery deadlines and failure assumptions]

A warning that must arrive within two rounds reaches every node in the intact star. A single hub failure isolates all the leaves.

#v(0.45em)
For the same link budget, compare the probability of reaching every receiver by the deadline under a specified model of failures.

#v(0.45em)
Keep the *forwarding rule* fixed while changing the *topology*. Then test a second rule on the same graphs.
