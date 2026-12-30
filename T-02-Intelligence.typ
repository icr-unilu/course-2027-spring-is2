#import "@preview/touying:0.7.4": themes
#import themes.metropolis: title-slide
#import "themes/embodied.typ": embodied-theme
#import "slide-components.typ": lead, caption, commons-photo

#show: embodied-theme.with([Intelligence], duration: 60)

// Inline illustrations for the conceptual models.
#let illustration(body, view-height: 260, width: 70%) = align(center, image(bytes(
  "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 900 " + str(view-height) + "'>"
  + "<defs><marker id='arrow' markerWidth='8' markerHeight='8' refX='7' refY='4' orient='auto-start-reverse'><path d='M0,0 L8,4 L0,8 Z' fill='#23373b'/></marker><linearGradient id='food'><stop offset='0' stop-color='#f8fafb'/><stop offset='1' stop-color='#ffc17c'/></linearGradient></defs>"
  + "<style>text{font-family:Fira Sans,sans-serif;fill:#23373b;font-size:29px}.small{font-size:24px}.big{font-size:36px;font-weight:bold}.accent{fill:#eb811b}.box{fill:#edf3f4;stroke:#23373b;stroke-width:2}.edge{stroke:#23373b;stroke-width:3;fill:none;marker-end:url(#arrow)}</style>"
  + body + "</svg>"
), format: "svg", width: width))

#title-slide()

= Intelligence and Behaviour

== What is Intelligence?

#lead[The term applies to different levels of organisation]

#grid(columns: (1fr, 1fr), gutter: 1.3cm,
 [*A bacterium*

  Moves towards favourable conditions.

  *An ant colony*

  Organises exploration without a central controller.
 ],
 [*A human*

  Revises a route after learning that a bridge is closed.

  *An artificial system*

  Solves a problem, navigates a room or produces a fluent answer.
 ],
)

In a colony, the relevant competence may belong to the group even when individual members have very limited capabilities.

== Operational Criteria for Intelligence

#lead[Attributing intelligence depends on the criterion of evaluation]

A navigation test specifies a *task*, an *environment* and a *performance measure*.

- The task is to reach an exit from an unfamiliar starting point.
- The environment determines the available observations and actions.
- Performance can be measured by the excess distance over a shortest feasible route.

#v(0.5em)
If the test is always the same maze, how would we distinguish navigation from memorisation?

== Generality of a Competence

#lead[Achieving goals across different environments]

Legg and Hutter connect intelligence with an agent's ability to succeed across a range of environments#cite(label("legg2007universal")).

A controller can achieve a high score by exploiting a regularity in a single environment.

- Vary the layout while preserving the navigation task.
- Separate performance on familiar layouts from transfer to new ones.
- Specify the limits on time, sensing and memory.

#v(0.4em)
The distribution of test environments affects the interpretation of the resulting score.

= Life and Intelligence

== Life and Intelligence (Part I)

#lead[Regulation and adaptation precede explicit reasoning]

Living organisms face changing conditions and must sustain the processes that keep them alive.

- Obtain resources and manage disturbances.
- Respond to opportunities and threats.
- Coordinate activity within the organism and with its surroundings.

#v(0.6em)
Damasio's biological account connects these competences with the later emergence of minds, feelings and consciousness#cite(label("damasio2021feeling")).

== Life and Intelligence (Part II)

#lead[Homeostasis: maintaining viable conditions]

- Keep essential variables within ranges compatible with life.
- Respond when nutrients, temperature or other conditions change.
- Regulate activity through feedback.

#illustration("<rect x='20' y='55' width='225' height='100' rx='12' class='box'/><text x='132' y='99' text-anchor='middle'>Sense</text><text x='132' y='132' text-anchor='middle'>conditions</text><rect x='335' y='55' width='230' height='100' rx='12' class='box'/><text x='450' y='99' text-anchor='middle'>Regulate</text><text x='450' y='132' text-anchor='middle'>activity</text><rect x='655' y='55' width='225' height='100' rx='12' class='box'/><text x='767' y='99' text-anchor='middle'>Change</text><text x='767' y='132' text-anchor='middle'>conditions</text><path d='M250 105 H330' class='edge'/><path d='M570 105 H650' class='edge'/><path d='M767 160 V220 H132 V160' class='edge'/>", view-height: 240)

Competence in maintaining life need not involve an explicit account of what the organism is doing.

== Life and Intelligence (Part III)

#lead[An organism has both internal and external challenges]

#grid(columns: (1fr, 1fr), gutter: 1.4cm,
 [*Maintain life*

  Acquire energy, nutrients and materials.

  Regulate the conditions needed for continued activity.
 ],
 [*Avoid threats*

  Detect harmful conditions.

  Change activity or location to reduce danger.
 ],
)

#v(0.8em)
Here, “goal” describes the organisation of behaviour; it need not imply a consciously formulated intention.

== Life and Intelligence (Part IV)

#lead[More differentiated bodies require coordination]

Multicellular organisms can contain specialised systems for movement, digestion, circulation and other functions.

- Nervous systems support coordination within many animal bodies.
- They connect information about internal conditions with information about the surroundings.
- In Damasio's account, this biological organisation also grounds feelings and conscious experience#cite(label("damasio2021feeling")).

#v(0.5em)
Life and successful regulation existed before nervous systems.

== Bacterial Competence (Part I)

#lead[Chemotaxis in _Escherichia coli_]

The bacterium alternates relatively straight *runs* with *tumbles* that change its direction#cite(label("berg1972chemotaxis")).

#v(0.3em)
- During a run, the bacterium responds to changes in the concentration of an attractant over time.
- A favourable change tends to prolong the run.
- Over many runs, this asymmetry produces a net drift up the gradient.

#v(0.3em)
The mechanism requires a short history of local measurements. It can operate without a spatial map.

== Bacterial Competence (Part II)

#lead[Quorum sensing and population density]

#grid(columns: (1.35fr, 1fr), gutter: 1cm, align: horizon,
  [
    In *quorum sensing*, bacteria produce and detect signals that can alter gene expression#cite(label("diggle2007quorum")).

    The local concentration depends on how quickly the signal accumulates and disperses.

    Equal concentrations can arise from different population sizes if the rates of diffusion differ.
  ],
  [
    #commons-photo("T-02/e-coli", "Scanning electron micrograph of Escherichia coli",
      "E._coli_Bacteria_(7316101966).jpg", "NIAID", height: 6.2cm)
    #caption[_E. coli_ under the scanning electron microscope.]
  ],
)

= From Being to Knowing

== Explicit and Non-explicit Intelligence (Part I)

#lead[Non-explicit competence maintains life without describing its own rules]

In Damasio's terminology, this competence can be embodied in chemical and physiological organisation#cite(label("damasio2021feeling")).

- Regulation proceeds without instructions formulated by the organism.
- Responses can support survival without an explicit model of the situation.
- A successful response need not be accompanied by conscious understanding.

#v(0.6em)
This is the broad biological sense in which we discuss intelligence before minds.

== Explicit and Non-explicit Intelligence (Part II)

#lead[Explicit intelligence involves mental representations]

Objects, actions and relationships can be represented internally and brought into thought.

- Perception supplies information about current conditions.
- Memory brings past experience into the present.
- Reasoning can compare alternatives and their consequences.

#v(0.7em)
A person can imagine a situation, consider a response and explain the choice.

== Explicit and Non-explicit Intelligence (Part III)

#lead[Human activity benefits from both forms of competence]

#table(columns: (1fr, 1fr), inset: 9pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*Non-explicit*], [*Explicit*],
 [Much physiological regulation proceeds without deliberation.],
 [We can represent a problem and consciously consider alternatives.],
 [Example: adjustments involved in maintaining internal bodily conditions.],
 [Example: noticing thirst and deciding where to obtain water.],
)

#v(0.6em)
Conscious reasoning operates within a living body whose activity it does not continuously supervise.

== Feelings and Emotions (Part I)

#lead[Feelings connect the state of the body with experience]

In Damasio's account, feelings are mental experiences related to the condition of the living organism#cite(label("damasio2021feeling")).

- Hunger, thirst and bodily comfort concern the state of life within us.
- Information from inside the body contributes through *interoception*.
- Body and nervous system interact continuously.

#v(0.6em)
A feeling is experienced by the organism, rather than being only a variable recorded by an external observer.

== Feelings and Emotions (Part II)

#lead[An emotional response and the feeling of it are distinguishable]

#grid(columns: (1fr, 1fr), gutter: 1.3cm,
 [*Emotion*

  A coordinated biological state involving changes in bodily activity and behaviour.

  Example: a threatening event triggers defensive preparation.
 ],
 [*Feeling*

  The subjective experience associated with bodily conditions or an emotional response.

  Example: experiencing fear.
 ],
)

#v(0.5em)
Emotion includes mechanisms and responses, not only the conscious report of a feeling#cite(label("adolphs2018emotion")).

== Feelings and Emotions (Part III)

#lead[Homeostatic feelings and emotional feelings]

#table(columns: (1fr, 1fr), inset: 9pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*Homeostatic feelings*], [*Emotional feelings*],
 [Concern ongoing bodily conditions and their regulation.],
 [Accompany emotional responses to events, memories or imagined situations.],
 [Hunger, thirst, pain or bodily well-being.],
 [Experienced fear, anger, joy or sadness.],
)

#v(0.7em)
Remembering or imagining an event can also evoke an emotional response.

== Feelings and Emotions (Part IV)

#lead[Emotion, attention and decision making]

A perceived threat can trigger physiological changes, redirect attention and interrupt an ongoing action.

#v(0.4em)
The *feeling* associated with these changes contributes to the evaluation of possible actions. A remembered event can also evoke the response#cite(label("damasio2021feeling")).

#v(0.4em)
The distinction between an observable response and the experience of that response becomes central to the study of consciousness.

== Perception (Part I)

#lead[Information comes from outside and inside the organism]

#text(size: 18pt)[
#table(columns: (1.2fr, 1.7fr, 1.8fr), inset: 8pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*Mode*], [*Concerns*], [*Examples*],
 [Exteroception], [The surrounding world], [Hearing a crash],
 [Proprioception], [Body position and motion], [Sensing a bent elbow],
 [Interoception], [Internal bodily conditions], [Feeling a racing heart],
)
]

#v(0.7em)
The nervous system integrates these signals into a percept#cite(label("damasio2021feeling")).

== Perception (Part II)

#lead[The body is both what is sensed and part of the sensing system]

#grid(columns: (1fr, 1fr), gutter: 1.3cm,
 [*Perceiving the surroundings*

  External events affect sensory organs.

  The nervous system constructs representations of objects and events.
 ],
 [*Perceiving bodily conditions*

  The nervous system receives signals from the body and also regulates it.

  Changes in physiology affect subsequent signals and experience.
 ],
)

#v(0.6em)
A change in heart rate can be sensed by the organism and can itself result from the organism’s response to a stimulus.

== Mind and Mental Images

#lead[Mind as a process]

In Damasio’s account, the *mind* consists in the ongoing formation of mental images through perception and recall#cite(label("damasio2021feeling")).

- An image can represent a sound, a bodily state, an object or a relation.
- Memory allows the organism to evoke contents in the absence of the corresponding stimulus.
- Combining perceived and recalled contents makes it possible to represent situations beyond the present one.

#v(0.3em)
The term _image_ extends across sensory modalities and includes non-verbal representations.

== Perspective and Self-Reference

#lead[Perspective provides a frame of reference for mental contents]

#grid(columns: (1fr, 1fr), gutter: 1.1cm, align: top,
  [
    *Spatial perspective*

    The location and orientation of the sense organs help the organism represent an object’s position relative to its own body.
  ],
  [
    *Bodily perspective*

    Interoceptive signals contribute to feelings that represent the current condition of that same organism.
  ],
)

#v(0.6em)
Damasio relates *self-reference* to this common origin. Both the perception of an object and the feeling it elicits refer to the same organism#cite(label("omicini2025living")).

== Consciousness in Damasio’s Account

#lead[The relation between mental contents and their subject]

Damasio distinguishes the production of mental images from the experience of those images as *one’s own*#cite(label("damasio2021feeling")).

- Perception and memory supply information about objects, events and their relations.
- Feelings supply information about the living organism in which these processes occur.

#v(0.35em)
In this account, consciousness arises when the organism experiences mental contents from its own perspective.

== The Organism as a Frame of Reference

#lead[Integration of bodily signals, perception and memory]

#illustration("<rect x='20' y='20' width='220' height='70' rx='10' class='box'/><text x='130' y='63' text-anchor='middle'>Body conditions</text><rect x='340' y='20' width='220' height='70' rx='10' class='box'/><text x='450' y='50' text-anchor='middle'>World</text><text x='450' y='80' text-anchor='middle'>perception</text><rect x='660' y='20' width='220' height='70' rx='10' class='box'/><text x='770' y='63' text-anchor='middle'>Memory</text><path d='M130 95 L360 175' class='edge'/><path d='M450 95 V170' class='edge'/><path d='M770 95 L540 175' class='edge'/><rect x='280' y='180' width='340' height='80' rx='12' class='box'/><text x='450' y='213' text-anchor='middle'>Experienced</text><text x='450' y='246' text-anchor='middle'>mental contents</text><text x='450' y='310' text-anchor='middle' class='small'>From the perspective of this living organism</text>", view-height: 325, width: 65%)

The organism supplies the point of reference that relates these mental contents to one another#cite(label("damasio2021feeling")).

== Consciousness and Reportability

#lead[Which observations distinguish competing accounts of consciousness?]

A theory of consciousness relates a proposed mechanism to the conditions under which experience occurs#cite(label("seth2022theories")).

#v(0.35em)
A verbal report gives an experimenter access to what a subject can communicate. Producing the report also involves attention, memory and language.

#v(0.35em)
In artificial systems, generating a first-person description is an observable capability. Attributing subjective experience requires a separate argument.

= Artificial Intelligence

== Artificial Intelligence (Part I)

#lead[Models of thought and models of behaviour]

Russell and Norvig distinguish several approaches to artificial intelligence (AI)#cite(label("russell2021aima")).

#table(columns: (1fr, 1fr), inset: 10pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*Human reference*], [*Rational reference*],
 [Thinking like humans], [Reasoning according to normative principles],
 [Acting like humans], [Acting effectively towards objectives],
)

#v(0.5em)
These choices imply different models and different evaluation criteria.

== Artificial Intelligence (Part II)

#lead[An operational question about observable behaviour]

Turing's imitation game replaces an abstract question about thinking with a test based on conversational interaction#cite(label("turing1950computing")).

- Specify what the evaluator can observe.
- Compare responses under defined conditions.
- Judge behaviour through that interface.

#v(0.6em)
Performance in a conversational test leaves the internal mechanism underdetermined.

== Artificial Intelligence (Part III)

#lead[Three distinct dimensions of a system]

#table(columns: (1fr, 2.6fr), inset: 9pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*Dimension*], [*Object of study*],
 [Intelligence], [Competence across tasks and environments.],
 [Autonomy], [Control over goals, decisions and actions.],
 [Consciousness], [Subjective experience and its possible physical basis.],
)

#v(0.7em)
Fluent language, effective action and extensive autonomy do not by themselves settle the question of consciousness.

= Civilisations and Intelligence

== The Kardashev Scale (Part I)

#lead[From individual minds to collective capabilities]

The unit of analysis can also be a civilisation and its technology.

Kardashev proposed a classification by the *power a civilisation can harness*#cite(label("kardashev1964transmission")).

#table(
  columns: (auto, 1fr, auto),
  inset: 8pt,
  stroke: none,
  table.header([*Type*], [*Scale*], [*Approximate power*]),
  [I], [Planetary], [$10^16$ W],
  [II], [Stellar], [$10^26$ W],
  [III], [Galactic], [$10^36$ W],
)

#text(size: 0.8em)[These are modern reference values#cite(label("gray2020extended")). Kardashev placed Type I near the power use of Earth in the 1960s.]

== The Kardashev Scale (Part II)

#lead[Type II — stellar capabilities]

#grid(
  columns: (0.9fr, 1.2fr),
  gutter: 0.8cm,
  [
    Harnessing power comparable to the output of a star.

    *Dyson's proposal*

    A large population of artificial collectors around a star would alter the spectrum of the radiation visible to a distant observer.

    #text(size: 0.85em)[A Dyson swarm of orbiting collectors illustrates the energy-harvesting idea without requiring a solid shell#cite(label("dyson1960infrared")).]
  ],
  [
    #image("images/T-02/dyson-swarm.jpg", width: 100%, height: 8cm, fit: "contain")
    #align(center)[#text(size: 0.6em)[#link("https://commons.wikimedia.org/wiki/File:Dyson_Swarm_realistic_representation_cropped.jpg")[Dyson swarm — concept illustration]

Archibald Tuttle · Wikimedia Commons · #link("https://creativecommons.org/licenses/by-sa/4.0/")[CC BY-SA 4.0].]]
  ],
)

== The Kardashev Scale (Part III)

#lead[Limits of power as an indicator of intelligence]

The scale captures *one observable dimension* of a civilisation's capabilities.

Several properties remain outside its scope.

- Learning, reasoning and creativity
- Efficiency in the use of resources
- Cooperation and collective well-being

A civilisation could improve by using energy *better*, without using *more*#cite(label("ivanov2020classification")).

= Human Intelligence and Stupidity

== The Basic Laws of Human Stupidity (Part I)

#lead[Carlo M. Cipolla's satirical lens on human behaviour]

Paraphrasing the first three laws#cite(label("cipolla2021stupidity")):

+ We systematically underestimate how widespread stupidity is.
+ Cipolla assumes independence between stupidity and a person's other characteristics.
+ Stupidity harms others while the actor gains nothing or also loses.

#v(0.7em)
Cipolla classifies actions by their consequences. The essay offers no psychometric measure of individual intelligence.

== The Basic Laws of Human Stupidity (Part II)

#lead[The danger lies in underestimating destructive behaviour]

Paraphrasing the remaining laws#cite(label("cipolla2021stupidity")):

#enum(start: 4,
 [Other people fail to anticipate the damage stupidity can cause.],
 [Cipolla ranks the stupid actor as the most dangerous type, even compared with the self-interested wrongdoer.],
)

#v(0.8em)
The classification uses two quantities, the consequences for the actor and the consequences for others.

== The Basic Laws of Human Stupidity (Part III)

#lead[Evaluate consequences for the actor and for others]#cite(label("cipolla2021stupidity"))

#illustration("<rect x='100' y='40' width='350' height='190' fill='#e6eff2'/><rect x='450' y='40' width='350' height='190' fill='#e1f1e8'/><rect x='100' y='230' width='350' height='190' fill='#f6e6e3'/><rect x='450' y='230' width='350' height='190' fill='#fff0d8'/><path d='M75 230 H835' class='edge'/><path d='M450 445 V15' class='edge'/><text x='275' y='120' text-anchor='middle' class='big'>Helpless</text><text x='275' y='160' text-anchor='middle'>Self − / Others +</text><text x='625' y='120' text-anchor='middle' class='big'>Intelligent</text><text x='625' y='160' text-anchor='middle'>Self + / Others +</text><text x='275' y='310' text-anchor='middle' class='big'>Stupid</text><text x='275' y='350' text-anchor='middle'>Self − / Others −</text><text x='625' y='310' text-anchor='middle' class='big'>Bandit</text><text x='625' y='350' text-anchor='middle'>Self + / Others −</text><text x='830' y='265' text-anchor='end' class='small'>Effect on the actor →</text><text x='460' y='30' class='small'>Effect on others ↑</text><text x='450' y='485' text-anchor='middle' class='small'>Zero-payoff cases lie on the axes.</text>", view-height: 500, width: 55%)

== The Basic Laws of Human Stupidity (Part IV)

#lead[Individual and collective costs of route selection]

A navigation service diverts traffic through residential streets.

- Drivers may initially reduce their journey time.
- Residents bear the additional noise and congestion.
- Widespread adoption changes the travel times on which the recommendation was based.

#v(0.7em)
A system can optimise its local objective while producing undesirable collective consequences.

= Thinking Fast, Slow (and Artificial Thinking)

== Thinking, Fast, Slow and Artificial (Part I)

#lead[Kahneman's two modes of thinking]

#table(columns: (1fr, 1fr), inset: 10pt, stroke: 0.4pt + rgb("d8dfe1"),
 [*System 1*], [*System 2*],
 [Fast, automatic and associative.], [Effortful, deliberative and demanding of attention.],
 [Recognising a familiar face or understanding a simple phrase.], [Checking a calculation or comparing alternatives.],
)

#v(0.6em)
Fast processing can be highly competent; deliberate reasoning can also be mistaken. These are functional descriptions, not two anatomical boxes#cite(label("kahneman2011thinking")).

== Thinking, Fast, Slow and Artificial (Part II)

#lead[External advice and the evaluation of evidence]

Shaw and Nave propose a *System 3*: artificial cognition consulted outside the human brain#cite(label("shaw2026thinking")).

- It can supplement intuition and deliberation.
- It can also supply an answer that the person adopts without checking.
- Their experiments show that correct advice can help while faulty advice can reduce performance.

#v(0.7em)
To measure reliance, compare the same decision with correct advice, misleading advice and no advice.

== Thinking, Fast, Slow and Artificial (Part III)

#lead[External help does not remove the need for judgement]

#grid(columns: (1fr, 1fr), gutter: 1.2cm,
 [*Cognitive offloading*

  An external aid reduces demands on internal processing#cite(label("risko2016offloading")).

  We can still define the task and evaluate the result.
 ],
 [*Cognitive surrender*

  AI output is adopted with little scrutiny, replacing personal evaluation#cite(label("shaw2026thinking")).

  A plausible answer is accepted without adequate checking.
 ],
)

#v(0.6em)
An estimate of cognitive surrender requires cases in which the advice is wrong and the participant could detect the error.

= Conclusion

== Intelligence Beyond Explicit Reasoning (Part I)

#lead[From maintaining life to experiencing and knowing]

- An organism can regulate its activity before it can reason explicitly.
- Perception integrates signals about the world and the body.
- In Damasio’s account, feelings connect mental contents to the state of the organism.

== Intelligence Beyond Explicit Reasoning (Part II)

#lead[Implications for artificial systems]

- A feedback controller can regulate a variable without representing a goal explicitly.
- A planner can reason about alternative courses of action by representing their consequences.
- Generalisation concerns performance outside the conditions used for development.

#v(0.55em)
A further distinction concerns *autonomy*. An agent may select the means of achieving a goal supplied by another agent.
