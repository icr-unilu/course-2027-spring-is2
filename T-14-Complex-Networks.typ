#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, artwork

#show: embodied-theme.with([Complex Networks], duration: 35)

// Core for a shared CSS meeting: modelling, the two topology slides, clustering,
// the shortcut comparison and the exercise. Other sections extend the lesson.
#let plot = artwork.with("T-14")

#title-slide()

= Topology as a Model

== Who Hears About the Blocked Door?

#lead[R07 detects the obstruction at Belval and sends a warning]

- Each node now represents a robot.
- An undirected edge means both robots can exchange a message in one round.
- A robot that receives the warning forwards it to its neighbours in the next round.

#v(0.4em)
A robot can be close enough to hear the warning yet unable to reach the sender. Which graph captures each relation?

== Same Local Rule, Different Topology (Part I)

#lead[A warning is forwarded across one link per round]

#plot("same-rule", "A six-node path and a six-node star with the same five edges, with an endpoint as the source in both", width: 90%)

#caption[In each connected graph, five links join six robots. Orange marks the source.]

== Same Local Rule, Different Topology (Part II)

#lead[When does the warning reach the most distant robot?]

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
Both graphs have mean degree $2 times 5 / 6 = 5/3$. Why does the mean hide the role of the hub?

== Clustering

#lead[How often are a node's neighbours linked to one another?]

#plot("clustering", "Node A has three neighbours with one edge among the three possible neighbour pairs", width: 62%)

#caption[At A, three neighbour pairs are possible and one is linked. The local clustering coefficient is $1/3$.]

= Network Models

== Random Graphs

#lead[How would we generate a random comparison for the six robots?]

- In $G(n,p)$, each of the $n(n-1)/2$ potential undirected edges is included independently with probability $p$.
- Expected degree is $(n-1)p$. Individual realisations differ.
- With six robots and $p=1/3$, we expect five edges. Must every sample have five?#cite(label("gilbert1959random"))

== Small Worlds (Part I)

#lead[Local clusters and short paths can coexist]

#plot("shortcuts", "A ring lattice and the same lattice with three edges rewired into shortcuts", width: 88%)

#caption[The rewired graph has the same number of edges. Which quantity changed more in relative terms, clustering or mean path length?]

== Small Worlds (Part II)

#lead[Compare a regular lattice, a rewired graph and a random baseline]

- Measure clustering and mean shortest-path length.
- A few shortcuts can shorten paths while much local clustering survives.
- Compare with random graphs of similar size and density#cite(label("watts1998smallworld")).

#v(0.4em)
Specify how you handle unreachable pairs when graphs can be disconnected.

== Preferential Attachment

#lead[How can a hub arise as a network grows?]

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
Would adding a radio relay change which pairs of robots can block the doorway?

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
  [Path], [5 rounds to reach all], [2 of 5 online robots reached],
  [Star], [2 rounds to reach all], [1 of 5 online robots reached],
)

#v(0.45em)
On the path, a link from the second to the fourth robot bridges the gap. In the star, one link between the source and another leaf recovers one receiver.

== Designing the Communication Network

#lead[Would you choose the star for a fleet of six robots?]

With reliable links it saves three rounds. Losing the hub isolates every leaf.

#v(0.45em)
What would you have to know about failure rates and delivery deadlines to choose between the two networks?

#v(0.45em)
Keep the *forwarding rule* fixed while changing the *topology*. Then test a second rule on the same graphs.
