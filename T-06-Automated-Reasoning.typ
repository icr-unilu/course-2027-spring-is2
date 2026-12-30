#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme

#show: embodied-theme.with([Automated Reasoning], duration: 55)

#import "slide-components.typ": lead, caption, pair, card, code, artwork
#let pic = artwork.with("T-06")

#title-slide()

= Classical Reasoning

== The Automated Reasoning Problem

#lead[Does a conjecture follow from the assumptions?]

#align(center)[#text(size: 1.4em)[$ S models phi $]]

- $S$ represents the assumptions or knowledge base.
- $phi$ represents a property or conjecture.
- The representation determines which question the solver actually answers.

#v(0.4em)
If $S$ omits the snow on a mountain pass, what can a proof about route availability tell us?#cite(label("russell2021aima"))

== Proofs and Countermodels

#lead[Two complementary ways to investigate a claim]

#pair(
  card([Refutation], [Show that $S union {not phi}$ is inconsistent: no model satisfies both the assumptions and the negated conjecture.]),
  card([Countermodel], [Find a model satisfying $S union {not phi}$: the assumptions hold while the conjecture is false.]),
)

#v(0.4em)
A timeout supplies neither a proof nor a countermodel#cite(label("robinson1965resolution")).

== Automated and Interactive Proving

#lead[Who guides the construction of a proof?]

#pair(
  card([Automated prover], [Searches for a proof without requiring a human to choose each step.]),
  card([Interactive prover], [Combines human-selected structure or lemmas with machine-checked steps and automation.]),
)

#v(0.5em)
Which part of the proof could we delegate once a human has supplied a useful lemma?

== Decidability and Limits

#lead[What does a timeout tell us about validity?]

- A *decision procedure* terminates with yes or no for every input in its scope.
- First-order validity is *semi-decidable*: a complete fair proof search can find every valid formula, but need not halt on an invalid one.
- A resource limit can leave a particular problem *unknown*.

#v(0.3em)
Restricting the logic or the problem can make decision procedures possible#cite(label("russell2021aima")).

== Reasoning as Search

#lead[Separate valid steps from the strategy that selects them]

- *Inference system:* which derivation steps are allowed?
- *Search strategy:* which rule and data should be considered next?
- *Guarantees:* soundness, completeness and termination are separate properties.

#v(0.4em)
A sound rule can derive the same fact indefinitely. Which property does that put at risk?

== Satisfiability (Part I)

#lead[Encode a choice as propositional constraints]

The Fellowship must choose one route: Caradhras ($C$) or Moria ($M$). Snow blocks Caradhras.

#align(center)[#text(size: 1.15em)[$ (C or M) and (not C or not M) and not C $]]

- $C or M$: choose at least one route.
- $not C or not M$: do not choose both.
- $not C$: exclude the blocked pass.

#v(0.3em)
A satisfying assignment is $C = "false"$, $M = "true"$.

== Satisfiability (Part II)

#lead[How much search does this instance require?]

#align(center)[$ (C or M) and (not C or not M) and not C $]

#table(columns: (1fr, 1.85fr, 1.65fr), stroke: (x: none, y: 0.6pt + rgb("#d1dcde")), inset: 9pt,
  table.header([*Unit clause*], [*Forced assignment*], [*Remaining constraint*]),
  [$not C$], [$C = "false"$], [$M$],
  [$M$], [$M = "true"$], [All clauses satisfied],
)

#v(0.4em)
Unit propagation suffices here. DPLL branches when choices remain and backtracks on conflicts#cite(label("davis1962machine")). Which choice reappears if we remove $not C$?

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
Which stable model survives if we add the integrity constraint #raw(":- via_caradhras.")?#cite(label("lifschitz2019asp"))

== Abductive Reasoning

#lead[The beacon of Gondor is lit. Has someone called for help?]

#grid(columns: (1fr, 1.1fr), gutter: 1.1cm, align: top,
  [
    #image("images/T-06/beacon.jpg", width: 100%, height: 6.1cm, fit: "contain",
      alt: "A beacon burning at dusk on Dover’s Hill.")
    #caption[#link("https://commons.wikimedia.org/wiki/File:Burning_beacon_on_Dover%27s_Hill_-_geograph.org.uk_-_8065067.jpg")[_Burning beacon on Dover’s Hill_, Philip Halling] \
      Geograph / #link("https://creativecommons.org/licenses/by-sa/2.0/")[CC BY-SA 2.0]]
  ],
  [
    *Two hypotheses* fit the observation. The watch has raised the alarm, or the guards are testing the beacon.

    *Abduction* seeks hypotheses that explain the evidence and remain consistent with our background knowledge#cite(label("kakas1992abductive")).
  ],
)

#v(0.4em)
A test was scheduled for tonight. Does that rule out an alarm?

= Verification and Applications

== Model Checking (Part I)

#lead[Check a specified property against a system model]

- *Model:* states and possible transitions.
- *Property:* a formal statement about allowed behaviour.
- *Check:* establish the property or return a counterexample.

#v(0.5em)
For a team of $n$ robots, each with three local states, there are up to $3^n$ joint states to consider#cite(label("clarke1999model")).

== Model Checking (Part II)

#lead[Can we guarantee that the Ring-bearer is never detected?]

#pic("model-checking", "Wearing the Ring from the hidden state allows detection.", height: 8cm)

#caption[The sequence Hidden → Worn → Hidden avoids detection. Why does one safe execution tell us so little?]

== Reasoning about Actions

#lead[Describe change without forgetting what stays the same]

- *Preconditions:* when can an action be performed?
- *Effects:* which properties change after it?
- *Frame problem:* how do we represent what remains unchanged?

#v(0.5em)
Frodo travels from the Shire to Rivendell. Which rule lets us infer that he still carries the Ring?#cite(label("russell2021aima"))

== Logic in Intelligent Systems

#lead[Three engineering roles]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Specify], [Describe beliefs, action conditions or domain knowledge.]),
  card([Program], [Use rules and constraints to compute decisions.]),
  card([Verify], [Check safety properties or interaction protocols.]),
)

#v(0.4em)
A route can satisfy the encoded constraints and still be hazardous. Which assumptions would you verify before departure?

== What a Solver’s Answer Establishes

#lead[What may the agent conclude?]

#table(columns: (1fr, 2.45fr), stroke: (x: none, y: 0.6pt + rgb("#d1dcde")), inset: 10pt,
  table.header([*Result*], [*Interpretation*]),
  [Proof], [The claim follows from the premises in a sound calculus.],
  [Countermodel], [The premises can hold while the claim is false.],
  [Finite failure], [The search exhausted the alternatives for this query.],
  [Timeout], [The procedure ran out of time. The question remains open.],
)

#v(0.45em)
Which of these results could justify closing a route to traffic?
