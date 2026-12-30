#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, code
#import "diagrams.typ": agent-environment, input-output

#import "themes/robotics-diagrams.typ": belval-map
#import "themes/belval-incident.typ": incident-log

#show: embodied-theme.with([Generative AI])

#title-slide()

= Models That Generate Content

== What Happened at the Door?

#belval-map(door: "blocked", height: 6.1cm)

#caption[In Planning, the robot had to find a detour from B. Here, the operator wants an incident report based on the robot's records.]

== From Events to a Report

#lead[What can we tell the operator from these three records?]

#incident-log

#v(0.5em)
Which record identifies the cause of the obstruction? Which records would you need to estimate the delay?

== Generative AI (Part I)

#lead[Which details did the generator add?]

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

    Would you mention the *boxes* in the report? Why?
  ],
)

== Generative AI (Part II)

#lead[How does the model produce a sample?]

#pair(
  card([Autoregressive models], [Build a sequence one token at a time, conditioned on the prefix.]),
  card([Diffusion models], [Generate samples through a learned sequence of denoising steps#cite(label("ho2020diffusion")).]),
)

#v(0.5em)
We focus on autoregressive text generation for the incident report.

== Foundation Models and LLMs

#lead[Which part of the application checks the report?]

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
If the log doubles in length, will the request still fit? Count instructions, evidence and the space reserved for the answer.

== Attention

#lead[Which robot does “it” refer to?]

#code[
```text
R07 waited at B. R12 used the side corridor.
It resumed delivery three minutes later.
```
]

#v(0.5em)
Self-attention combines information from token positions using context-dependent weights. In a causal decoder, each position can attend only to itself and earlier positions#cite(label("vaswani2017attention")).

== From Scores to Text (Part I)

#lead[Each decoding step chooses one continuation]

#input-output(input: "Token prefix", process: "Token scores", output: "New token", height: 5.3cm)

#v(0.4em)
The model scores the next token. Append the selected token and repeat until a stop condition or output limit is reached.

== From Scores to Text (Part II)

#lead[Decoding changes which continuations are likely]

#lesson-table((1.45fr, 1fr),
  table.header([Candidate continuation after “R07”], [Illustrative probability]),
  [stopped], [0.60],
  [waited], [0.30],
  [turned], [0.10],
)

#v(0.4em)
Greedy decoding selects “stopped”. Sampling from this distribution gives a 40% chance of choosing another word. What happens as we lower the temperature?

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

#lead[What information must the incident report preserve?]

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
Inspect the retrieved records first. Which failure could we fix by improving retrieval alone?

== Using Tools

#lead[How long after the first report did delivery resume?]

#pair(
  card([Model], [Maps “how long between the blockage and resumption?” to an elapsed-time query.]),
  card([Tool], [Looks up the timestamps, checks the event types and subtracts the times.]),
)

#v(0.5em)
The timestamps in E41 and E43 are *three minutes apart*. The door might still be blocked if the robot took a detour.

== From Application to Agent

#lead[An agent uses observations to decide what to do next]

#agent-environment(height: 6cm, agent-detail: true)

#caption[The controller can ask for more evidence, call a permitted tool or stop with an answer. See the same loop in Systems, Autonomy and Reasoning Agents.]

= Evaluating Generative Systems

== When a Fluent Answer Is Wrong

#lead[Which claim would you keep in the incident report?]

#pair(
  card([Supported], [R07 requested a reroute at 14:28.]),
  card([Unsupported], [A defective door sensor caused the delay.]),
)

#v(0.5em)
A failed sensor and a stack of boxes are competing hypotheses. Which additional observation could distinguish them?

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

== Exercise: Which Claims Survive the Logs?

#lead[Which claims can the operator verify?]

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
What should the report say about the delay if E43 is missing?

== What Makes the Report Usable?

#lead[What would you send to the operator?]

#quote(block: true)[
  R07 reported the B–C passage blocked at 14:26 (E41) and requested a reroute at 14:28 (E42). Delivery resumed at 14:29 (E43). The log gives neither the cause nor the route taken.
]

#v(0.35em)
Which checks could an application perform automatically before releasing this text?
