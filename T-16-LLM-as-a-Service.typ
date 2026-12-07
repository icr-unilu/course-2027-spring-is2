#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme, lesson-table
#import "slide-components.typ": lead, caption, pair, card, code

#import "themes/belval-incident.typ": incident-log

#show: embodied-theme.with([LLM as a Service])

#title-slide()

= From Model to Endpoint

== The Same Incident, Now Through an API

#lead[Turn R07's events into a record the operator can verify]

#incident-log

#v(0.5em)
In Generative AI we asked whether the report followed from the log. Now trace what the client sends and what it accepts back.

== What Does the Client Call?

#lead[An application calls a service that runs a model]

#grid(columns: (1fr, 1fr, 1fr), gutter: 0.6cm, align: top,
  card([Client], [Builds the request, sends it and handles the response.]),
  card([Service], [Accepts requests, schedules inference and reports errors or usage.]),
  card([Model], [Generates candidate output from the supplied context.]),
)

#v(0.5em)
The incident reporter sends the instructions and the evidence it is allowed to share. It checks the response before presenting it.

== Local Server, Hosted API or Gateway?

#lead[Decide where inference runs and where the data goes]

#lesson-table((1fr, 1.4fr, 1.45fr),
  table.header([Deployment], [Who operates inference?], [What to check]),
  [Local server], [You or your institution], [Hardware, model availability and maintenance],
  [Hosted API], [The provider], [Data terms, latency and quota],
  [Gateway], [An upstream provider selected by routing], [Routing policy, capabilities and data path],
)

#v(0.4em)
Ollama can serve a model locally. OpenRouter is an example of a gateway#cite(label("ollama2026chat"))#cite(label("openrouter2026api")).

== Compatibility

#lead[Matching request shapes is a starting point]

- Check the endpoint, authentication and deployed model identifier.
- Verify support for streaming, structured output and tool calls.
- Inspect errors, finish reasons and usage fields on the actual endpoint.

#v(0.5em)
A compatible client library may still need a small provider adapter.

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

#lead[A follow-up requires the relevant earlier messages]

#code[
```text
system     Summarise only facts supported by the log.
user       R07 reported a blockage at 14:26 and resumed at 14:29.
assistant  R07 reported a blockage at 14:26 and resumed at 14:29.
user       Which robot is this report about?
```
]

#v(0.5em)
For a stateless chat endpoint, the client sends the relevant history again. Bound its size as the conversation grows.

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

#lead[Measure the complete workflow]

- Record latency to first content and to completion when streaming.
- Count requests and generated tokens, including eligible retries.
- Check quotas and route-specific prices before estimating cost.

#v(0.5em)
At illustrative rates of 1 credit per million input tokens and 5 per million output tokens, 2,000 input and 300 output tokens cost 0.0035 credits.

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
A cached sample speeds up reruns while removing fresh sampling variability.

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

#lead[Send a schema and still validate the returned record]

#code[
```python
# Reuse the local request's model, messages and stream fields.
schema = {
    "type": "object",
    "properties": {"robot_id": {"type": "string"}},
    "required": ["robot_id"],
    "additionalProperties": False,
}
body = {**request_body, "format": schema}
```
]

#v(0.5em)
Send this body to the local chat endpoint. Parse the content as JSON and check that the ID occurs in the evidence.

== Tool Calling (Part I)

#lead[The model proposes a call. Application code executes it.]

#code[
```text
User         How long between the blockage and resumption?
Model        duration(robot_id="R07", start="blocked", end="resumed")
Application  Validate the arguments and read the matching events.
Tool result  180 seconds between the recorded events.
Model        R07 resumed three minutes after the blockage was logged.
```
]

#caption[The application handles permissions and feeds the tool result back into the context.]

== Tool Calling (Part II)

#lead[Keep the controller responsible for the boundary]

- Expose only the read-only operations needed for the report.
- Validate the requested tool, arguments and authorization.
- Bound tool calls and handle missing or ambiguous events explicitly.

#v(0.4em)
Distinguish a generated explanation from the record of which tools and inputs were actually used.

== Model Context Protocol

#lead[MCP standardises how an application discovers and calls tools]

- A server describes tools with names and input schemas.
- The application can expose selected tools to the model.
- The host and application still decide what execution is permitted#cite(label("mcp2025tools")).

= Evidence and Reproducibility

== What Can an Execution Trace Explain?

#lead[Answer questions with evidence at the right level]

#pair(
  card([Why this output?], [The report used two matching timestamps from the log and an elapsed-time tool. The trace can corroborate that sequence.]),
  card([What if an input changed?], [Remove the resumed event, rerun and check whether the system abstains. Compare runs to account for variability.]),
)

#v(0.4em)
An execution trace records a particular run. Use repeated observations to explain what the system typically does.

== Explaining a Policy from Traces

#lead[Summarise repeated behaviour as transitions between observable states]

#pair(
  card([Build a policy graph], [Group observations into states such as “blocked” and “rerouting”. Estimate action and transition frequencies from logged runs.]),
  card([Check fidelity], [Compare action distributions on held-out traces. Ask whether the chosen state description hides information used by the controller.]),
)

#v(0.5em)
Intentional policy graphs relate such patterns to candidate goals. These goals are hypotheses about behaviour at the chosen level of abstraction#cite(label("gimenez2026policy")).

== Replaying a Run

#lead[Log what you need to repeat the workflow or audit its result]

- Record provider, model identifier and revision when available, request settings and prompts.
- Record retrieved document versions, tool inputs and outputs, and validation outcomes.
- Store latency, usage and errors separately from sensitive data and credentials.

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
  [Both events present], [The verified interval is 180 seconds],
  [E43 is missing], [Report the missing event and an unknown interval],
  [Rate limit], [Retry after the delay within the configured budget],
)

#v(0.45em)
A fixture can feed all three cases to the client. A separate service test measures real latency and response quality.

== An Auditable Incident Report

#lead[An LLM call is one stage in a verifiable application]

- Make the request, response and failure cases explicit.
- Validate outputs and tool calls at the application boundary.
- Keep evidence that supports evaluation and replay.
