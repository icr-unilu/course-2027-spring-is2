#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, code, commons-photo

#import "themes/belval-incident.typ": incident-log

#show: embodied-theme.with([LLM as a Service])

#let generation = json("data/examples.json").generation

#title-slide()

= From Model to Endpoint

== The Incident Reporter as a Client

#lead[Turn R07's events into a record the operator can verify]

#incident-log

#v(0.5em)
The client selects relevant events, passes them to a generation service and checks the resulting names and times against the original records.

== Client, Service and Model

#grid(columns: (1.12fr, 1fr), gutter: 1.05cm, align: horizon,
  [
    The *client* selects the records it may share and sends a request.

    The *service* schedules inference. The *model* generates a candidate report.

    The client may lose the connection after inference has started. The absence of a reply leaves the outcome uncertain.
  ],
  commons-photo("T-16/racks", "Rows of physical server racks in a data centre",
    "Datacenter_Server_Racks_(22370909788).jpg", "Carl Lender", height: 6.4cm),
)

== Deployment Options

#lead[Decide where inference runs and where the data goes]

#lesson-table((1fr, 1.4fr, 1.45fr),
  table.header([Deployment], [Inference operator], [Operational constraints]),
  [Local server], [You or your institution], [Hardware, model availability and maintenance],
  [Hosted API], [The provider], [Data terms, latency and quota],
  [Gateway], [An upstream provider selected by routing], [Routing policy, capabilities and data path],
)

#v(0.4em)
Ollama can serve a model locally. OpenRouter is an example of a gateway#cite(label("ollama2026chat"))#cite(label("openrouter2026api")).

== Choosing an Inference Service

#lead[Five criteria for deploying the incident reporter#cite(label("ciatto2026governance"))]

#lesson-table((1fr, 3fr),
  table.header([Criterion], [Evidence for a deployment decision]),
  [Quality], [Correct event references and abstention on incomplete logs],
  [Cost], [Cost per accepted report at the expected workload],
  [Control], [Ability to select a version, test changes and roll back],
  [Compliance], [Permitted recipients and retention periods for incident data],
  [Time to market], [Time to provision, integrate and validate the service],
)

== Following the Data Through a Gateway

#lead[One endpoint can involve several organisations#cite(label("ciatto2026governance"))]

#align(center)[$ "Client" arrow.r "Gateway" arrow.r "Inference provider" $]

- The client sends the selected events. The gateway chooses a provider according to its routing policy.
- A fallback can change which provider receives the same events after a failure.
- If the operator permits only one inference provider, disable fallback to other providers and test the failure case.

#v(0.3em)
For a reproducible evaluation, record which provider and model revision actually served the request when that information is available.

== Compatibility

#lead[Two services can accept the same request and differ in their responses]

- Check the endpoint, authentication and deployed model identifier.
- Verify support for streaming, structured output and tool calls.
- Inspect errors, finish reasons and usage fields on the actual endpoint.

#v(0.5em)
Run the same validation tests against each service before switching endpoints.

== A Chat Request (Part I)

#lead[Send the model identifier and the messages for this turn]

#code[
```bash
curl -fsS http://localhost:11434/api/chat \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "qwen3:4b",
    "messages": [{"role": "user", "content":
      "Summarise E41: R07 reported B-C blocked at 14:26."}],
    "stream": false
  }'
```
]

#caption[Local Ollama example. Start the server and make the named model available first, e.g. with `ollama pull qwen3:4b`#cite(label("ollama2026chat")).]

== A Chat Request (Part II)

#lead[Review both the output and the status of generation]

#code[
```json
{
  "model": "qwen3:4b",
  "message": {"role": "assistant", "content": "R07 reported a blockage at 14:26."},
  "done": true,
  "done_reason": "stop"
}
```
]

#caption[Illustrative response with a subset of the fields. The useful payload for this call is `message.content`.]

== Conversation State

#lead[The client decides which turns to include in a stateless request]

#code[
```text
system     Summarise only facts supported by the log.
user       R07 reported a blockage at 14:26 and resumed at 14:29.
assistant  Delivery resumed three minutes after the report.
user       Include the robot identifier in the summary.
```
]

#v(0.5em)
Only the first user message identifies R07. Omitting that turn removes the evidence for the identifier from the request.

= Designing the Client

== A Request from Python

#lead[Keep the service and model configurable]

#code[
```python
import os
from openai import OpenAI

client = OpenAI(base_url=os.environ["LLM_BASE_URL"],
                api_key=os.environ["LLM_API_KEY"],
                timeout=30.0, max_retries=0)
messages = [{"role": "user", "content": "Summarise E41: R07 reported B-C blocked."}]
result = client.chat.completions.create(
    model=os.environ["LLM_MODEL"], messages=messages)
print(result.choices[0].message.content)
```
]

#caption[Example using the Chat Completions interface with OpenRouter. Set `LLM_BASE_URL` to `https://openrouter.ai/api/v1` and use a supported model and a secret supplied outside the source file#cite(label("openrouter2026api")).]

== Streaming

#lead[Streaming changes when the client receives data]

#pair(
  card([Whole response], [The client receives a completed payload. Useful for parsing a structured record.]),
  card([Stream], [The client consumes fragments and can show progress before completion.]),
)

#v(0.5em)
Synchronous versus asynchronous I/O is a separate choice. Accumulate fragments and handle errors before accepting a final result.

== Latency, Limits and Cost

#lead[Compute the cost of each attempt from its input and output token counts]

#lesson-table((1.2fr, 1fr, 1.9fr, 1.3fr),
  table.header([Token type], [Count], [Credits per million], [Credits]),
  ..generation.cost.flatten(),

)

#v(0.35em)
At these illustrative rates, one attempt costs *#generation.total credits*. A second attempt can incur a second charge even if only one report reaches the client.

Record time to first content and time to completion separately.

== Timeouts and Retries

#lead[Pick a bounded response to failure]

#pair(
  card([Transient service failure], [For eligible timeouts, rate limits or server errors, use a small retry budget with exponential backoff and jitter. Respect Retry-After when supplied.]),
  card([Permanent request failure], [Fix malformed payloads, invalid credentials or unsupported parameters before sending again.]),
)

#v(0.4em)
A timeout can occur after processing started. A new request may consume quota again.

== Caching

#lead[Reuse a previous response only when the inputs still match]

- Include the request, model, parameters and evidence version in the cache key.
- Separate cached replay from fresh inference in experiments.
- Set an expiry and an access policy for cached records.

#v(0.5em)
Replaying a single cached sample a hundred times gives one observation of model behaviour. Counting each replay as a fresh sample biases an evaluation.

= Structured Output and Tools

== Structured Output (Part I)

#lead[Turn generated text into a candidate incident record]

#code[
```json
{
  "robot_id": "R07",
  "event": "blocked",
  "timestamp": "14:26",
  "cause": null
}
```
]

#v(0.4em)
Specify required fields, allowed event names and how to represent absent evidence.

== Structured Output (Part II)

#lead[Validate the shape and check factual claims separately]

#pair(
  card([Schema validation], [Verify required fields, permitted event labels and value types.]),
  card([Domain validation], [Verify the ID and timestamp against the actual log. Check that the event justifies the claimed cause.]),
)

#v(0.5em)
When supported, request a schema from the API. For local Ollama, the chat `format` field accepts a JSON Schema#cite(label("ollama2026structured")).

== Structured Output (Part III)

#lead[A minimal schema for extracting the robot ID]

#code[
```python
schema = {"type": "object",
          "properties": {"robot_id": {"type": "string"}},
          "required": ["robot_id"], "additionalProperties": False}
prompt = "Extract robot_id as JSON. E41: R07 reported B-C blocked."
body = {"model": "qwen3:4b", "stream": False, "format": schema,
        "messages": [{"role": "user", "content": prompt}]}
```
]

#v(0.5em)
The object with robot ID “R12” satisfies this schema. A comparison with E41 rejects it because the record identifies R07.

== Tool Calling (Part I)

#lead[The model proposes a call. Application code executes it.]

#code[
```text
User         Calculate the interval from the report to resumption.
Model        duration(robot_id="R07", start="blocked", end="resumed")
Application  Validate the arguments and read the matching events.
Tool result  180 seconds between the recorded events.
Model        R07 resumed three minutes after the blockage was logged.
```
]

#caption[The application handles permissions and feeds the tool result back into the context.]

== Tool Calling (Part II)

#lead[The application enforces the scope of each tool call]

- Expose only the read-only operations needed for the report.
- Validate the requested tool, arguments and authorization.
- Bound tool calls and handle missing or ambiguous events explicitly.

#v(0.4em)
The execution trace should identify the operation, its arguments and its result. A sentence generated by the model cannot establish that the call occurred.

== Model Context Protocol

#lead[MCP standardises how an application discovers and calls tools]

- A server describes tools with names and input schemas.
- The application can expose selected tools to the model.
- The host and application still decide what execution is permitted#cite(label("mcp2025tools")).

= Evidence and Reproducibility

== Evidence From Execution Traces

#lead[Separate the reconstruction of a run from a claim about typical behaviour]

#pair(
  card([Reconstruction], [Check which event records reached the model and which timestamps the tool used to compute the interval.]),
  card([Intervention], [Remove the resumption event and repeat the experiment. Measure how often the system still reports a duration.]),
)

#v(0.4em)
Keep the remaining inputs fixed and compare both conditions over repeated runs.

== Explaining a Policy from Traces

#lead[Summarise repeated behaviour as transitions between observable states]

#pair(
  card([Build a policy graph], [Group observations into states such as “blocked” and “rerouting”. Estimate action and transition frequencies from logged runs.]),
  card([Check fidelity], [Compare action distributions on held-out traces. Ask whether the chosen state description hides information used by the controller.]),
)

#v(0.5em)
Intentional policy graphs relate such patterns to candidate goals. These goals are hypotheses about behaviour at the chosen level of abstraction#cite(label("gimenez2026policy")).

== Replaying a Run

#lead[Replaying a recorded response tests the client independently of the provider]

- Record provider, model identifier and revision when available, request settings and prompts.
- Record retrieved document versions, tool inputs and outputs, and validation outcomes.
- Record latency, usage and errors. Exclude credentials and redact sensitive fields before logging.

#v(0.4em)
Compare repeated runs using the same inputs and checks. A reported seed alone does not control provider revisions or routing.

== Exercise: Test the Incident Reporter

#lead[For each case, write one assertion for the client]

1. E41 and E43 are available and the requested robot is R07.
2. E43 is absent but the model proposes an elapsed time.
3. The service returns HTTP 429 followed by a successful response.

#v(0.45em)
Which of these cases can we reproduce without calling a live provider?

== Debrief: Test the Contract

#lead[Check the client against known inputs and failures]

#lesson-table((1.2fr, 2fr), table.header([Case], [Expected client behaviour]),
  [Both events present], [The verified interval is #generation.seconds seconds],
  [E43 is missing], [Report the missing event and an unknown interval],
  [Rate limit], [Retry after the delay within the configured budget],
)

#v(0.45em)
A fixture can feed all three cases to the client. A separate service test measures real latency and response quality.

== An Auditable Incident Report

#lead[The claim about elapsed time has a short chain of evidence]

#lesson-table((1.1fr, 2.75fr),
  table.header([Evidence], [What the operator can verify]),
  [E41 and E43], [The records concern R07 at 14:26 and 14:29.],
  [Tool trace], [The elapsed-time calculation returned #generation.seconds seconds.],
  [Validation], [The client checked the event types and robot ID.],
)

#v(0.45em)
The interval measures time from the report to resumption. Establishing how long the passage was blocked would require the onset and clearance times.
