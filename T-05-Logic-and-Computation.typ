#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme

#show: embodied-theme.with([Logic and Computation], duration: 35)

#import "slide-components.typ": lead, caption, pair, card, code, artwork, commons-photo
#let pic = artwork.with("T-05")

#title-slide()

= Consequence and Proof

== Computational Logic

#lead[Where does logic enter an agent architecture?]

- *Represent computation:* describe a system, state or requirement.
- *Reason about computation:* justify that a property follows.
- *Perform computation:* execute a logic program by answering queries.

#v(0.5em)
An agent can use rules to choose an action. We can also ask whether those rules ever permit an unsafe choice#cite(label("russell2021aima")).

== Syntax and Semantics

#lead[Writing expressions and interpreting them are different activities]

#pair(
  card([Syntax], [Which expressions are well formed, and which inference steps are allowed?]),
  card([Semantics], [What do those expressions mean in an interpretation, and when are they true?]),
)

#v(0.5em)
A conclusion is *entailed* when it is true in every model of the premises.

== Inference Rules

#lead[Which way does the inference go?]

#grid(columns: (1.45fr, 1fr), gutter: 1.1cm, align: horizon,
  [
    $p$ stands for “the One Ring is destroyed”. \
    $q$ stands for “Sauron is defeated”.

    #align(center)[#text(size: 1.4em)[$ frac(p quad p arrow.r q, q) $]]

    *Modus ponens* licenses the step to $q$.

    If we knew $q$ and $p arrow.r q$, could we infer $p$?
  ],
  commons-photo("T-05/one-ring", "Replica of the One Ring on a rock",
    "The_One_Ring_(31626343711).jpg", "Tony Hisgett", height: 6.1cm),
)

== Soundness and Completeness

#lead[How do proofs relate to truth in every model?]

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
If a proof exists, will *this search strategy* find it?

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

#lead[Forward chaining: from known facts towards a conclusion]

#pic("forward-chaining", "Two premises jointly entail that Aragorn protects the Ring.", height: 8cm)

#caption[Apply a rule to established premises; add the derived conclusion.]

== Proof Search (Part II)

#lead[Backward chaining: from a goal towards required premises]

#pic("backward-chaining", "The goal of proving protection generates two subgoals about guarding and carrying.", height: 8cm)

#caption[Select a rule for the goal; try to establish each of its premises.]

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

#lead[Which substitution makes the two terms identical?]

- Terms include variables, constants and structured expressions.
- A substitution replaces variables with terms.
- Unification finds a substitution making two expressions identical.

#code[#raw("guards(X, frodo)  and  guards(aragorn, frodo)\n\nUnifier: X = aragorn", block: true)]

#caption[Can the same variable match two different constants in #raw("guards(X, X)") and #raw("guards(aragorn, frodo)")?]

== A Logic Program

#lead[Who protects the One Ring?]

#code[#raw("guards(aragorn, frodo).\nguards(legolas, frodo).\ncarries(frodo, ring).\n\nprotects(X, Item) :- guards(X, Bearer), carries(Bearer, Item).", block: true)]

#v(0.4em)
The query #raw("protects(X, ring)") returns #raw("X = aragorn") and #raw("X = legolas").

#caption[A simplified model of the Fellowship: guarding the bearer counts as protecting the item.]

== Executing a Query

#lead[Backward reasoning turns one goal into subgoals]

#code[#raw("protects(aragorn, ring)\n    => guards(aragorn, Bearer), carries(Bearer, ring)\n    => carries(frodo, ring)     [Bearer = frodo]\n    => empty goal: success", block: true)]

- Unify the selected goal with the head of a rule.
- Replace it with the instantiated body.
- Continue until no subgoal remains.

#caption[An informal SLD-resolution trace for the program on the preceding slide.]

== Success, Failure and Search

#lead[What do we learn when the interpreter gives no answer?]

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
*Which reasoning tasks can be automated, and what can a solver's answer establish?*
