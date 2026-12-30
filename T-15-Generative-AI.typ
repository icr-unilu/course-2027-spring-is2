#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, code
#import "diagrams.typ": agent-environment, input-output

#import "themes/robotics-diagrams.typ": belval-map
#import "themes/belval-incident.typ": incident-log

#show: embodied-theme.with([Generative AI])

#let generation = json("data/examples.json").generation

#title-slide()

= Models That Generate Content

== Reporting an Obstruction at Belval

#belval-map(door: "blocked", height: 6.1cm)

#caption[In Planning, the robot had to find a detour from B. Here, the operator wants an incident report based on the robot's records.]

== From Events to a Report

#lead[The event log constrains the contents of the report]

#incident-log

#v(0.5em)
The records establish the order and timing of events. They contain no observation of the cause or the route eventually taken.

== Generative AI (Part I)

#lead[A generated image is one possible interpretation of a description]

#grid(columns: (1.22fr, 1fr), gutter: 1.05cm, align: horizon,
  [
    #image("images/T-15/blocked-passage.png", width: 100%,
      alt: "An imagined robot faces a doorway filled with cardboard boxes")
    #caption[AI-generated illustration. The log contains no photograph.]
  ],
  [
    *E41 · 14:26* \
    R07 reported a blocked passage between B and C.

    A generator can render the incident as text, an image or a spoken report.

    The *boxes* appear only in the generated image. Treating them as evidence would add an unsupported cause to the report.
  ],
)

== Generative AI (Part II)

#lead[Two families of generative models]

#pair(
  card([Autoregressive models], [Build a sequence one token at a time, conditioned on the prefix.]),
  card([Diffusion models], [Generate samples through a learned sequence of denoising steps#cite(label("ho2020diffusion")).]),
)

#v(0.5em)
We focus on autoregressive text generation for the incident report.

== Foundation Models and LLMs

- A *foundation model* is trained for reuse across a range of downstream tasks.
- A *large language model* (LLM) learns patterns in token sequences. Some models also accept images or audio.
- An *application* adds context, instructions, checks and an interface to the model.

#v(0.5em)
The same pre-trained LLM can support summarisation, extraction and question answering#cite(label("brown2020language")).

= Inside a Language Model

== Tokens and Context

#lead[The model processes a sequence of tokens]

- A token can encode a word, part of a word or punctuation.
- Token boundaries and counts depend on the tokenizer.
- The *context window* limits the sequence the model can process in one call.

#v(0.5em)
A request for a long log needs room for the instructions, the evidence and the tokens generated in response.

== Attention

#lead[Representing a pronoun in context]

#code[
```text
R07 waited at B. R12 used the side corridor.
It resumed delivery three minutes later.
```
]

#v(0.5em)
In a causal decoder, the representation of “It” can depend on both R07 and R12. Self-attention forms weighted sums of values from the current and preceding positions. The weights alone do not establish which robot resumed delivery.

== From Scores to Text (Part I)

#lead[Each decoding step chooses one continuation]

#input-output(input: "Token prefix", process: "Token scores", output: "New token", height: 5.3cm)

#v(0.4em)
The model scores the next token. Append the selected token and repeat until a stop condition or output limit is reached.

== From Scores to Text (Part II)

#lead[Temperature rescales the distribution before sampling]

#align(center)[$ p_i (T) = p_i^(1/T) / (sum_j p_j^(1/T)), quad T > 0 $]

#lesson-table((1.45fr, 1fr, 1fr),
  table.header([Next token after “R07”], [$T=1$], [$T=0.5$]),
  ..generation.table.flatten(),
)

#v(0.35em)
In this three-token example $p_i$ denotes the probability at $T=1$. At $T=0.5$ the probabilities are squared and normalised. Greedy decoding always selects “stopped”.

== Training, Adaptation and Use

#lead[Changing weights and changing context have different effects]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Pre-training], [Learn general patterns from a large corpus.]),
  card([Post-training], [Adapt behaviour for tasks such as following instructions.]),
  card([Inference], [Use the current weights and context to generate an output.]),
)

#v(0.5em)
Examples in a prompt can steer the current response without an update to model weights#cite(label("brown2020language")).

= Building a GenAI Application

== Prompt Templates

#lead[Separate the task, variable evidence and required output fields]

#code[
```text
Task: Summarise the incident in two sentences.
Evidence: {log_excerpt}
Output: Include the robot ID and timestamp.
If the cause is missing, label it unknown.
```
]

#v(0.5em)
Keep the template fixed when comparing outputs. Record which excerpt filled the placeholder.

== Retrieval-Augmented Generation (Part I)

#lead[Supply evidence at inference time]

- *Retrieve* relevant passages from the operating manual or event archive.
- *Augment* the request with those passages and stable source identifiers.
- *Generate* an answer that points back to supporting passages#cite(label("lewis2020retrieval")).

#v(0.4em)
For this report, retrieve E41–E43. The record IDs let the operator check the claims directly.

== Retrieval-Augmented Generation (Part II)

#lead[Separate retrieval errors from generation errors]

#pair(
  card([Missing evidence], [The retriever returns E41 and E42. The record of resumption, E43, is absent.]),
  card([Misused evidence], [All three events are present. The report still claims that staff removed boxes.]),
)

#v(0.5em)
Check whether E43 reached the model before changing the prompt. A retriever can recover a missing event, but cannot supply a cause that nobody recorded.

== Using Tools

#lead[Computing the interval between two recorded events]

#pair(
  card([Model], [Selects the elapsed-time operation and identifies the events to compare.]),
  card([Tool], [Looks up the timestamps, checks the event types and subtracts the times.]),
)

#v(0.5em)
E41 and E43 are *#generation.seconds seconds apart*. Delivery may have resumed via a detour while the door was still blocked.

== From Application to Agent

#lead[An agent uses observations to decide what to do next]

#agent-environment(height: 6cm, agent-detail: true)

#caption[The controller can ask for more evidence, call a permitted tool or stop with an answer. See the same loop in Systems, Autonomy and Reasoning Agents.]

= Evaluating Generative Systems

== When a Fluent Answer Is Wrong

#lead[A claim can be plausible and still lack supporting evidence]

#pair(
  card([Supported], [R07 requested a reroute at 14:28.]),
  card([Unsupported], [A defective door sensor caused the delay.]),
)

#v(0.5em)
The second claim needs separate evidence, such as a diagnostic trace from the door controller. A reroute request alone cannot establish a sensor failure.

== Evaluate Against a Task

#lead[Set the criteria before comparing prompts or models]

- *Grounding:* every factual claim is supported by a recorded event or cited record.
- *Coverage:* all critical events appear in the report.
- *Abstention:* the system states when the evidence cannot establish a cause.

#v(0.5em)
Use cases with complete logs, missing events and conflicting records.

== LLM as a Judge

#lead[A model can apply a rubric at scale]

- Supply a criterion, the answer and the evidence it should use.
- Check agreement with human assessments on a labelled sample.
- Inspect disagreements and test for order or verbosity effects#cite(label("zheng2023judge")).

#v(0.5em)
Use ordinary code for timestamp arithmetic, schema validation and exact ID checks.

== Exercise: Checking Claims Against Events

#incident-log

1. R07 reported a blockage at 14:26.
2. Delivery resumed three minutes after the blockage was logged.
3. R07 took the side corridor because the door sensor failed.

#v(0.4em)
For each claim, cite an event, give the calculation or identify the missing evidence.

== Debrief: Keep the Evidence With the Claim

#lead[Every reported fact needs a check the operator can repeat]

#lesson-table((1.45fr, 2fr),
  table.header([Claim], [Check]),
  [Blockage reported at 14:26], [Grounded in E41],
  [Three minutes elapsed], [Subtract the timestamps in E41 and E43],
  [Route and cause], [Need a navigation trace and evidence about the door],
)

#v(0.4em)
With E43 missing, the time of resumption is unknown. A reroute request is insufficient evidence of movement.

== Incident Report With Event References

#quote(block: true)[
  R07 reported the B–C passage blocked at 14:26 (E41) and requested a reroute at 14:28 (E42). Delivery resumed at 14:29 (E43). The log gives neither the cause nor the route taken.
]

#v(0.35em)
The client can verify event identifiers and timestamps directly. Checking a causal claim requires evidence that distinguishes competing explanations.
