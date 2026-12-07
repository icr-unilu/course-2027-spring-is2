#import "@preview/touying:0.7.4": *
#import themes.metropolis: *
#import "@preview/fontawesome:0.6.2": *
#import "utils.typ": *
#import "slide-components.typ": lead, caption

// Separate deck explaining the course policy for generative artificial intelligence.
// Timetable, rooms and project deadlines will be announced on Moodle.
#let pdfpc-config = pdfpc.config(
  duration-minutes: 25,
  last-minutes: 5,
  note-font-size: 12,
  disable-markdown: false,
)

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: self => self.info.institution,
  config-common(
    preamble: pdfpc-config,
    show-bibliography-as-footnote: bibliography(title: none, "bibliography.bib"),
  ),
  config-info(
    title: [Intelligent Systems 2],
    subtitle: [Using generative artificial intelligence responsibly],
    author: author_list(
      (
        (first_author("Matteo Magnini"), "matteo.magnini@uni.lu"),
        ("Souvick Das", "souvick.das@uni.lu"),
      ),
      logo: "images/logo_unilu_fr.svg",
      width: 20%,
    ),
    date: [Summer Semester 2026/2027],
    institution: [University of Luxembourg],
    logo: context {
      if utils.slide-counter.get().first() > 1 {
        align(right, image("images/logo_unilu_short.svg", height: 1cm))
      }
    },
  ),
)

#set text(font: "Fira Sans", weight: "light", size: 20pt)
#set par(leading: 0.65em)
#show footnote.entry: set text(size: 0.7em)


#title-slide()

= Responsibility and Disclosure

== Scope of this policy

#lead[You remain responsible for your submission]

Generative artificial intelligence (GenAI) may assist your project work.

This policy covers its use in:
- code, experiments and analysis;
- reading, writing and references;
- figures, tables and presentation material.


== Cognitive locus

#lead[Critical thinking]

The _cognitive locus_ is the person (or software) who directs the work and makes the intellectual decisions#cite(label("shaw2026thinking")).

You must retain control over:
- the question, objectives and specifications;
- design choices and experimental methodology;
- verification of code, claims and sources;
- interpretation of results and final conclusions.

#v(0.5em)
You must be able to explain and defend what you submit.\
If you do not know what you did you just _autopiloted_!


== No autopilot and cognitive surrender

#lead[Who made the decision?]

- *Autopilot* means accepting an output you have not understood and checked.
- *Cognitive surrender* means giving the tool the decision itself.
- If the model proposes an architecture, explain which requirement it satisfies and which test could show it fails.

== A responsible working process

#lead[Keep control of each decision]

1. Write down what the output must do and give the tool a bounded task.
2. Inspect the result. Test the code against your specification or check the claim against its source.
3. Decide what to keep and record where the tool contributed.

== A GenAI disclosure is mandatory

#lead[Name each tool and explain what you used it for]

Include a clearly labelled _GenAI use disclosure_ in the project report.

- Name each tool and its model or version when available.
- Identify the task and the affected code, figure or report section.
- Describe the check you actually performed.

#v(0.4em)
If you used no GenAI assistance, state this explicitly. \
A disclosure does not make an otherwise improper use acceptable.


== Example of a useful disclosure

#lead[Illustrative example (adapt it to your actual use).]

#text(size: 18pt)[
    We used ChatGPT to draft a plotting script from specifications we wrote.\
    The affected file is `scripts/plot_results.py`.

    We inspected the data selection and aggregation,
    checked the summary values against the experiment output,
    and ran the script on the saved results.

    We also used the tool to turn our own bullet points into prose in Section 3.\
    We reviewed every sentence and checked that it introduced no new claims.
]

= Using Assistance in Practice

== Appropriate use (Part I)

#lead[Code generation]

- Example request:
  write a Python function that reads these experiment files,
  groups results by controller and seed,
  and computes the specified summary statistics.
  Reject missing columns and include tests for the supplied examples.

- Your work continues after generation:
    - Inspect the algorithm, assumptions and dependencies.
    - Test normal cases, edge cases and invalid inputs.
    - Revise the implementation and explain the final choices.


== Appropriate use (Part II)

#lead[Text summarisation and rewriting]

A model may help you obtain an initial summary of a text you provide:
- compare the summary with the original passage;
- check omissions, qualifications and technical terminology;
- read the relevant original material before relying on its claims;
- cite the original source for the claims it supports.

#v(0.6em)
A generated summary is a reading aid. Your use of the source must reflect what you verified in the original.

== Appropriate use (Part III)

#lead[Prose from your own notes]

You may ask a tool to turn an outline or bullet list into readable prose:
- provide the points, evidence and intended structure;
- check that the prose preserves your meaning;
- remove invented details, results and references;
- make sure you can defend every statement.

#v(0.5em)
Disclose the writing assistance and identify the affected sections.


== Appropriate use (Part IV)

#lead[Ask for a precise reference, then check it yourself]

1. Locate the publication using #link("https://dblp.org")[DBLP], #link("https://scholar.google.com")[Google Scholar] or the publisher.
2. Read the passage, figure or result that supposedly supports your claim.
3. Cite the work only if the authors’ evidence supports what you wrote.

== Improper use (Part I)

#lead[Which parts of this submission can you verify?]

- A bibliography contains a paper no team member has opened.
- A team submits code nobody can explain or test.
- A report repeats a generated conclusion without checking the experimental evidence.

== Improper use (Part II)

#lead[Keep the source of every reproducible artefact]

- *Figures and tables.* Submit the data and the code that plots or aggregates them. An invented chart image breaks the link to your measurements.
- *Slides and diagrams.* Keep the editable Typst, LaTeX, HTML or diagram source. Check the claims and regenerate the output from that source.

== A language model inside your project

#lead[Document assistance and experimental methods]

Distinguish _GenAI assistance used to produce the work_ from _a model used by the system you investigate_.

- Disclose development and writing assistance in the report.
- Describe the system's model, inputs and configuration in the methods.
- Record execution traces and outputs needed for evaluation.
- Check how model errors affect the whole system.

#v(0.5em)
Both uses require human oversight.\
A disclosure cannot replace an experimental method description.
