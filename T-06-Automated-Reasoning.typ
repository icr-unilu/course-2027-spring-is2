#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme

#show: embodied-theme.with([Automated Reasoning], duration: 55)

#import "slide-components.typ": lead, caption, pair, card, code, artwork
#let pic = artwork.with("T-06")

#let sat = json("data/examples.json").sat

#title-slide()

= Classical Reasoning

== The Automated Reasoning Problem

#lead[Does a conjecture follow from the assumptions?]

#align(center)[#text(size: 1.4em)[$ S models phi $]]

- $S$ represents the assumptions or knowledge base.
- $phi$ represents a property or conjecture.
- The representation determines which question the solver actually answers.

#v(0.4em)
The conclusion is relative to $S$. An omitted road closure cannot constrain the routes in a model of $S$#cite(label("russell2021aima")).

== Proofs and Countermodels

#lead[Two complementary ways to investigate a claim]

#pair(
  card([Refutation], [Show that $S union {not phi}$ is inconsistent: no model satisfies both the assumptions and the negated conjecture.]),
  card([Countermodel], [Find a model satisfying $S union {not phi}$: the assumptions hold while the conjecture is false.]),
)

#v(0.4em)
A timeout supplies neither a proof nor a countermodel#cite(label("robinson1965resolution")).

== Automated and Interactive Proving

#lead[The division of work between a human and a proof procedure]

#pair(
  card([Automated prover], [Searches for a proof without requiring a human to choose each step.]),
  card([Interactive prover], [Combines human-selected structure or lemmas with machine-checked steps and automation.]),
)

#v(0.5em)
A human may supply an induction invariant and delegate the resulting proof obligations to a solver.

== Decidability and Limits

#lead[Decidability is a property of a class of problems]

- A *decision procedure* terminates with yes or no for every input in its scope.
- First-order validity is *semi-decidable*: a complete fair proof search can find every valid formula, but need not halt on an invalid one.
- A resource limit can leave a particular problem *unknown*.

#v(0.3em)
Restricting the logic or the problem can make decision procedures possible#cite(label("russell2021aima")).

== Reasoning as Search

#lead[Separate valid steps from the strategy that selects them]

- An *inference system* defines the admissible derivation steps.
- A *search strategy* chooses which rule to apply and to which premises.
- *Guarantees:* soundness, completeness and termination are separate properties.

#v(0.4em)
A strategy that repeatedly derives the same fact can fail to terminate even when every inference is sound.

== Satisfiability (Part I)

#lead[Encode a choice as propositional constraints]

The Fellowship must choose one route: Caradhras ($C$) or Moria ($M$). Snow blocks Caradhras.

#align(center)[#text(size: 1.15em)[$ (C or M) and (not C or not M) and not C $]]

- $C or M$: choose at least one route.
- $not C or not M$: do not choose both.
- $not C$: exclude the blocked pass.

#v(0.3em)
The unique satisfying assignment is $C = #sat.c$, $M = #sat.m$.

== Satisfiability (Part II)

#lead[Unit propagation fixes both truth values]

#align(center)[$ (C or M) and (not C or not M) and not C $]

#table(columns: (1fr, 1.85fr, 1.65fr), stroke: (x: none, y: 0.6pt + rgb("#d1dcde")), inset: 9pt,
  table.header([*Unit clause*], [*Forced assignment*], [*Remaining constraint*]),
  [$not C$], [$C = "false"$], [$M$],
  [$M$], [$M = "true"$], [All clauses satisfied],
)

#v(0.4em)
Unit propagation suffices here. DPLL branches when choices remain and backtracks on conflicts#cite(label("davis1962machine")). Removing $not C$ leaves #sat.count satisfying assignments.

= Defaults and Explanations

== Non-Monotonic Reasoning

#lead[Some conclusions should change when information changes]

#pair(
  card([Classical consequence], [Adding premises does not remove an earlier logical consequence.]),
  card([Default reasoning], [A conclusion drawn under a default assumption may be withdrawn when an exception becomes known.]),
)

#v(0.5em)
A default that Caradhras is usable must be withdrawn when a snow blockage is reported#cite(label("lifschitz2019asp")).

== Negation as Failure

#lead[Failure to establish a goal is not classical negation]

- Negation as failure succeeds when a goal *finitely fails* under the chosen operational semantics.
- A loop or timeout is not finite failure.
- New facts can invalidate conclusions previously drawn using failure.

#v(0.4em)
Failure to prove #raw("blocked(moria)") does not establish that Moria is safe.

== Answer Set Programming

#lead[Before the snow report, two routes remain possible]

#code[#raw("via_moria     :- not via_caradhras.\nvia_caradhras :- not via_moria.", block: true)]

#pair(
  card([Answer set 1], [#raw("{via_moria}")]),
  card([Answer set 2], [#raw("{via_caradhras}")]),
)

#v(0.4em)
The integrity constraint #raw(":- via_caradhras.") eliminates the second answer set#cite(label("lifschitz2019asp")).

== Abductive Reasoning

#lead[An explanation for the silent dog in _Silver Blaze_]

Holmes learns that someone took the horse from its stable at night. The watchdog raised no alarm#cite(label("doyle1894blaze")).

#v(0.2em)
*Hypothesis.* The dog knew the visitor. Given the dog’s usual behaviour, familiarity would explain the silence. The observation alone does not establish familiarity.

#v(0.25em)
*Abduction.* Given background knowledge $K$ and an observation $O$, seek a hypothesis $H$ such that#cite(label("kakas1992abductive"))
#align(center)[$ K union H models O quad "and" quad K union H " is consistent." $]

= Verification and Applications

== Model Checking (Part I)

#lead[Check a specified property against a system model]

- *Model:* states and possible transitions.
- *Property:* a formal statement about allowed behaviour.
- *Check:* establish the property or return a counterexample.

#v(0.5em)
For a team of $n$ robots, each with three local states, there are up to $3^n$ joint states to consider#cite(label("clarke1999model")).

== Model Checking (Part II)

#lead[Mutual exclusion at a doorway]

A robot that observes an empty doorway becomes _Ready_. In a separate step, it enters without checking again. Each step belongs to one robot.

#pic("model-checking", "A checks, B checks, A enters, B enters. Both robots occupy the doorway.", height: 5.85cm)

#caption[The shortest violation takes four steps. Making the check and entry atomic eliminates this counterexample and all other violations in the two-robot model.]

== Reasoning about Actions

#lead[The frame problem concerns what persists when an action changes the world]

- *Preconditions* specify when the robot can enter the doorway.
- *Effects* specify changes to the robot’s location and the occupancy of the doorway.
- *Persistence* accounts for unaffected facts, such as the parcel remaining on board.

#v(0.35em)
In STRIPS, facts that do not occur in an action’s add or delete lists retain their previous truth values#cite(label("russell2021aima")).

== Logic in Intelligent Systems

#lead[Three engineering roles]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Specify], [Describe beliefs, action conditions or domain knowledge.]),
  card([Program], [Use rules and constraints to compute decisions.]),
  card([Verify], [Check safety properties or interaction protocols.]),
)

#v(0.4em)
Verification concerns the encoded model. Validation concerns how well its assumptions describe the actual environment.

== What a Solver’s Answer Establishes

#lead[The result depends on the procedure and its assumptions]

#table(columns: (1fr, 2.45fr), stroke: (x: none, y: 0.6pt + rgb("#d1dcde")), inset: 10pt,
  table.header([*Result*], [*Interpretation*]),
  [Proof], [The claim follows from the premises in a sound calculus.],
  [Countermodel], [The premises can hold while the claim is false.],
  [Finite failure], [The search exhausted the alternatives for this query.],
  [Timeout], [The procedure ran out of time. The question remains open.],
)

#v(0.45em)
A countermodel refutes entailment. A timeout leaves entailment undecided.
