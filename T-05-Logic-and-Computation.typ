#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme

#show: embodied-theme.with([Logic and Computation], duration: 35)

#import "slide-components.typ": lead, caption, pair, card, code, artwork
#let pic = artwork.with("T-05")

#title-slide()

= Consequence and Proof

== Computational Logic

#lead[Logic as a language for representation, reasoning and computation]

- *Represent computation:* describe a system, state or requirement.
- *Reason about computation:* justify that a property follows.
- *Perform computation:* execute a logic program by answering queries.

#v(0.5em)
An agent can use rules to choose an action. We can also ask whether those rules ever permit an unsafe choice#cite(label("russell2021aima")).

== Syntax and Semantics

#lead[Writing expressions and interpreting them are different activities]

#pair(
  card([Syntax], [The grammar determines which expressions are well formed. A calculus specifies the permitted inference steps.]),
  card([Semantics], [An interpretation assigns meaning to the symbols and determines the truth of formulae.]),
)

#v(0.5em)
A conclusion is *entailed* when it is true in every model of the premises.

== Inference Rules

#lead[Modus ponens and the converse error]

#grid(columns: (1fr, 1fr), gutter: 1.15cm, align: top,
  [
    *Valid inference*
    #align(center)[#text(size: 1.35em)[$ frac(p quad p arrow.r q, q) $]]

    Every interpretation satisfying the premises satisfies the conclusion.
  ],
  [
    *Affirming the consequent*
    #align(center)[#text(size: 1.35em)[$ q, quad p arrow.r q quad cancel(models) quad p $]]

    A countermodel sets $p$ to false and $q$ to true. Both premises hold.
  ],
)

#v(0.35em)
This distinction matters when reasoning backwards from an observation to a possible explanation.

== Soundness and Completeness

#lead[Two directions of the correspondence between syntax and semantics]

#grid(columns: (1fr, 1fr), gutter: 1cm, align: top,
  [
    *Soundness*

    $ S tack.r phi quad arrow.r.double quad S models phi $

    Every formula we can derive follows from the premises.
  ],
  [
    *Completeness*

    $ S models phi quad arrow.r.double quad S tack.r phi $

    Every logical consequence of the premises has a derivation.
  ],
)

#v(0.5em)
Completeness of the calculus leaves open whether a particular search strategy will find a proof.

= Deduction as Computation

== Computation and Deduction

#lead[Automating deduction means choosing how to search]

#pair(
  card([Computation], [Apply a specified procedure to obtain a result.]),
  card([Deduction], [Construct evidence that a conclusion follows from assumptions.]),
)

#v(0.5em)
A proof-search strategy turns inference rules into an executable procedure#cite(label("kowalski1979algorithm")).

== Proof Search (Part I)

#lead[Forward chaining in _The Adventure of the Blue Carbuncle_]

#pic("forward-chaining", "The two recorded sales yield the two-hop relation between Oakshott and Windigate.", height: 8cm)

#caption[Holmes traces a batch of geese through a dealer’s ledger#cite(label("doyle1892blue")). Each fact concerns the same batch. The rule derives a supply relation through one intermediary.]

== Proof Search (Part II)

#lead[Backward chaining over the same sales records]

#pic("backward-chaining", "Working backwards from the two-hop relation requires finding the same intermediary in both sales.", height: 8cm)

#caption[To establish the relation between Oakshott and Windigate, find a single dealer who bought from the former and sold to the latter.]

== Proof Search (Part III)

#lead[Rules do not determine the whole computation]

- Several rules or subgoals may be available.
- The strategy decides which alternatives to explore and in what order.
- A branch may fail or continue forever, even when another branch succeeds.

#v(0.4em)
Suppose the first branch loops forever and the second contains a proof. What happens under depth-first search?

= Logic Programming

== Facts, Rules and Queries

#lead[One notation supports representation and execution]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Fact], [A statement supplied as part of the program.]),
  card([Rule], [A head can be established by establishing its body.]),
  card([Query], [A goal for which the interpreter seeks a derivation.]),
)

#v(0.4em)
For a definite rule, $A arrow.l B_1, dots, B_n$, read “to prove $A$, prove the body”#cite(label("robinson1965resolution")).

== Terms and Unification

#lead[Unification computes a substitution shared by every occurrence of a variable]

- Terms include variables, constants and structured expressions.
- A substitution replaces variables with terms.
- Unification finds a substitution making two expressions identical.

#code[#raw("sold(X, windigate)  and  sold(breckinridge, windigate)\n\nUnifier: X = breckinridge", block: true)]

#caption[#raw("sold(X, X)") cannot unify with #raw("sold(breckinridge, windigate)") because the two constants differ.]

== A Logic Program

#lead[Reconstructing a chain of sales]

#code[#raw("sold(oakshott, breckinridge).\nsold(breckinridge, windigate).\n\ntwo_steps(X, Z) :- sold(X, Y), sold(Y, Z).", block: true)]

The query #raw("two_steps(X, windigate).") succeeds with #raw("X = oakshott").

#v(0.4em)
The shared variable #raw("Y") requires the buyer in the first transaction to be the seller in the second.

== Executing a Query

#lead[Resolution with a shared variable]

#code[#raw("two_steps(X, windigate)\n    => sold(X, Y), sold(Y, windigate)\n    => sold(breckinridge, windigate)\n       [X = oakshott, Y = breckinridge]\n    => empty goal", block: true)]

Unifying the first subgoal binds #raw("Y"). Applying that substitution to the second subgoal leaves a fact already present in the program.

#caption[An SLD-resolution derivation with leftmost selection.]

== Success, Failure and Search

#lead[Operational outcomes of a query]

- *Success:* a derivation completes, possibly yielding variable bindings.
- *Finite failure:* the search finitely exhausts all alternatives without success.
- *Non-termination:* the search continues without returning an answer.

#v(0.5em)
If the first candidate fails, backtracking can still produce a different binding for #raw("X").

== Logic and Computation: Take-Home Messages

#lead[Representation, inference and control work together]

- Logic specifies relationships and justified inference steps.
- A search strategy controls how those steps are explored.
- Logic programming uses that exploration to compute answers.

#v(0.4em)
Even when the logical consequences are fixed, different search strategies can have different termination properties.
