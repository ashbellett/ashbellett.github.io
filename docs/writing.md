# Writing conventions

Project pages are written to these conventions. The notes keep their own form.

Voice:

- First person singular for what I built, ran and decided: "I benchmarked", not "we" or "the author".
- "You" only for something the reader does, such as playing the game or using a figure.
- The thing that acts is the subject: "the agent plans", "the server decides every hit".
- Present tense for what a system does, past tense for what was run and measured.
- Australian spelling. Contractions are fine.

Structure:

- The opening paragraph says what the project is, what it found or where it stands, and links to the code or to the thing itself.
- An analysis or a system then goes problem, method, results, limitations, what next. A showcase goes what it is, how it plays, what is in it.
- Headings are in sentence case and name their content, such as "Results" or "GPU benchmarks". They are not questions and have no colon.
- A term is defined where it first appears and keeps one name. A "sliding window" does not become "forgetting" two paragraphs later.
- The text introduces every figure and table before it appears.

Sentences:

- One claim to a sentence, stated plainly, with its reason or its number beside it.
- No contrast built on a template: "It's not just X, it's Y", "Not X, not Y, just Z", "Y rather than X", "not X but Y". Say Y, and name X only where a reader would otherwise assume it.
- A list in a sentence has as many items as there are things. Three adjectives, nouns or clauses in a row are checked one by one, and any that adds nothing goes.
- No participle tacked on the end to say why a fact matters, as in ", underscoring its role as a regional hub". If it matters, the next sentence says how.
- No question that the next sentence answers, such as "The result?" or "Why?".
- "From X to Y" is for a real range, with two ends and something between them, such as a span of time or a scale. Examples are introduced with "such as".
- A colon introduces a list, a definition or an example. It does not set up a reveal, as in "The question is simple: why?".
- A paragraph does not end on a short sentence for effect. "It isn't free." becomes what it costs.
- No italics for contrast, as in "*what* moved but rarely *why*".
- No em dashes. Use commas, brackets or a new sentence.
- No serial comma: "features, metrics and documents".

Tone:

- A fact is stated without a verdict on it. Nothing is "crucial", "pivotal", "vibrant" or "a testament to" something. The number or the example carries the weight.
- The specific thing is named where a general phrase would fit any project: the date, the paper, the dataset, the case that failed. No "experts say", "best practices" or "across many sectors".
- A page starts with its subject and stops after its last section. No opener that sets a scene ("In today's fast-paced digital landscape") and no closing summary ("In conclusion", "Overall"). A section on what comes next lists the work, without hopes for it.
- No hedge that dodges a claim: "arguably", "typically", "generally", "it's important to note". Where something is uncertain, the page says what is uncertain and by how much.

Words:

- These are not used outside a literal or technical sense, as "robust" has in statistics: the verbs delve, underscore, highlight, foster, harness, leverage, navigate, streamline, showcase, align and underpin, and the nouns and adjectives tapestry, landscape, realm, interplay, intricacies, multifaceted, nuanced, robust, seamless, pivotal and crucial.
- Nor are words that claim what the page should show, such as "simply", "clearly" and "powerful".
- "Is" and "are" stay plain. They do not become "serves as", "stands as" or "marks".

Lists and tables:

- Bullets are for items the reader scans or compares, such as spells or settings. Reasoning stays in paragraphs, and a paragraph is not broken into bullets to look organised.
- Items that share attributes go in a table. A bold name and a colon at the start of a bullet is for a list of named things only.
- No emoji, in headings or anywhere else.

Clean copy:

- Quotation marks and apostrophes are straight in the source, and the page shows one kind throughout. Markdown turns them into curly ones when the site is built, so a page written in HTML needs the same done to it.
- No markdown shows as text on the built page: no stray `**`, `#` or backtick.
- A link has no tracking parameters, such as `utm_source`.

Numbers:

- Words for one to twelve when counting things, and numerals from 13: "five spells", "31 spells". Always numerals with a unit symbol, in a range, for a result and in a table: "35 ms", "2 to 10 players".
- SI symbols after a space ("200 kB"), "%" closed up, "to" in a range, and dates as day, month, year ("8 to 14 March 2026").
- A result says what it was measured over and how sure it is: the questions, runs or replications behind it, and what any "±" or band means.
- A comparison names both sides and the measure: "95% of diagnostic runs, against 74% for RAG". A rounded figure takes "about".
- A claim that one thing does better than another points to the figure or table that shows it. What was not tested is said beside the result as well as in any limitations section.

Captions and links:

- A chart's or diagram's caption is full sentences: what it shows, then what to notice in it. A screenshot's caption is a label with no full stop, such as "The forest from the air".
- Alt text describes what is in the picture for someone who cannot see it.
- A link's text names where it goes.
