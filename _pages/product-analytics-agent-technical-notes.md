---
layout: page
title: "Product Analytics Agent: technical notes"
description: "How the Product Analytics Agent is built, evaluated and deployed: data model, simulator, retrieval, agent graph, results, GPU benchmarks, failure cases and Kubernetes."
permalink: /projects/product-analytics-agent/technical-notes
project: true
image:
  path: /assets/img/projects/product-analytics-agent.jpg
  width: 640
  height: 360
  alt: "A reference architecture for deploying the Product Analytics Agent"
twitter:
  card: summary_large_image
---

{%- comment -%}
The technical notes. Its figures are SVG files in
_includes/product-analytics-agent, some shared with the short post; see
_pages/product-analytics-agent.md. The page loads no script of its own.
{%- endcomment %}

# Product Analytics Agent: technical notes

This is the long version of [the Product Analytics Agent]({{ '/projects/product-analytics-agent' | relative_url }}): how the system is put together, from the simulated data to the Kubernetes deployment, how it was scored, and where it fails. It follows the system in the order data flows through it.

## 1. Architecture

There are three layers. Offline jobs build a simulated product's warehouse and its documents. A query engine and a search index serve them. The agent reaches both only through typed tools, so every number in an answer traces to a query and every quote to a document. An evaluation harness scores the answers against an answer key that the simulator writes alongside the data.

<figure class="chart">
{% include product-analytics-agent/agent-graph.svg %}
<figcaption>The agent&rsquo;s graph. The guardrails, the router and the resolver use Nemotron 3.5 Lightning, and the planner, the verifier and the synthesiser use Nemotron 3 Ultra. The six data tools the planner calls run in the query-engine service, and document search runs over Milvus.</figcaption>
</figure>

The question type decides the path. A definition needs only documents; a count needs only a metric; a diagnosis needs a dated change, a drill-down, the releases and incidents around it, and the documents that explain them. The verifier enforces those minimums without a model call before it asks a model whether the evidence answers the question.

The table gives the share of the agent's answers of each type that called each tool, with the tools named as in the figure. The tools the verifier requires for a type are in bold, and where a type needs one of two tools, both are.

| Tool | Diagnostic | Descriptive | Experiment | Definition | Qualitative |
| --- | --- | --- | --- | --- | --- |
| Change detection | **97%** | 19% | 0% | 0% | 0% |
| Metrics | **53%** | **65%** | 0% | 0% | 0% |
| Drill-downs | **90%** | 9% | 0% | 0% | 0% |
| Experiment analysis | 0% | 7% | **88%** | 0% | 0% |
| Read-only SQL | 7% | **21%** | 38% | 10% | 0% |
| Annotations | **97%** | 26% | 0% | 80% | 25% |
| Document search | **100%** | 47% | **100%** | **100%** | **100%** |
| Answers | 40 | 43 | 8 | 20 | 12 |

## 2. Jobs to be done and data model

The demo product has no name and no fixed category. It is defined by what its users are trying to get done, because those jobs recur across almost every software product, so the same simulator, metrics and questions carry over to any customer.

| Job | Entry → success events | Headline metric |
| --- | --- | --- |
| Get started | signup started → first value reached | Activation rate |
| Create | item create started → item created | Items per active user |
| Find | search performed → result opened | Search success rate |
| Collaborate | invite sent → invite accepted | Invite acceptance rate |
| Deliver | export started → export completed | Export success rate |
| Automate | integration connect started → connected | Accounts with an integration |
| Pay and manage | upgrade viewed → upgrade completed | Trial-to-paid conversion |
| Get help | help opened → article resolved | Self-serve resolution rate |

Every feature belongs to one job and names its entry, success and failure events, so a question can be about one feature ("is search working?") or a whole job ("are users succeeding at collaborating?").

The warehouse is a set of generic tables: users, plan history, sessions, events, billing events, features, experiments and assignments, releases and an event catalogue. Product-specific detail lives in JSON properties and catalogues rather than in new tables. Events share one envelope (event, time, user, session, platform, app version, surface, feature) with a properties object validated against that event's schema. IDs are 64-bit integers and repeated strings are dictionary-encoded, so 514 million events fit in an 80 GB GPU, and queries that don't need properties never load them.

**The semantic layer is the key design choice.** Metrics are defined once, in YAML, as one of four kinds: a count, a distinct count, a ratio of two filtered counts, or a cohort rate (the share of a cohort with an outcome within a window, such as week-4 retention). Filters name event roles, not event names, and a registry resolves them per feature, so "success rate" means the same thing for export and for search. The agent asks for a metric by name, with dimensions, filters and dates; a compiler validates the request and emits an engine-neutral plan, which DuckDB runs as SQL and cuDF runs as dataframe operations. Every result carries the SQL rendering of its plan, the definition and version used, the engine, its run time, and notes on anything adjusted, such as dates clipped to the data or cohorts too recent to be complete.

A metric whose definition changed keeps each version with its start date. A query uses the current version unless it asks for another, which matters: one planted scenario is a mid-year definition change that looks like a real drop.

**Drill-downs decompose a change.** drill_down compares two periods and splits the change across the segments of one dimension. For a rate, each segment's contribution separates into a mix effect (its share of the denominator moved) and a rate effect (its own rate moved), in a symmetric form that adds up exactly to the total. That separation is what exposes Simpson's paradox: retention can fall overall while every channel's retention is flat, because sign-ups moved to a worse channel. For distinct counts over segments a user can belong to several of, such as platform, the parts overlap, and the result says so rather than forcing them to add up.

A free-SQL tool exists as a fallback. It is read-only, row-limited, timed out and logged separately, so the evaluation can compare the two paths.

## 3. Simulator and planted scenarios

Evaluating an analytics agent on real data has a problem: nobody knows the true answer to "why did this drop?". So the product, its users and its documents are simulated, with the causes planted, and the simulator writes an answer key next to the warehouse.

The generative model runs one simulated day at a time, vectorised in NumPy:

1. New users arrive with a growth trend and seasonality. Each draws observable dimensions (country, platform, acquisition channel, company size, role) and hidden traits: engagement propensity, feature affinities, price sensitivity and churn risk.
2. Each user's chance of being active depends on propensity, weekday, tenure and plan.
3. Each active day produces sessions; within a session a Markov chain over surfaces and features emits events, with properties sampled from each event's schema.
4. Features follow an adoption curve after launch, with usage decaying from a novelty peak towards a steady level.
5. Trials, upgrades and cancellations depend on plan, price sensitivity and which features a user relies on.
6. Experiments randomly assign eligible users, and the treatment changes one parameter.
7. Each scenario changes parameters for its window and segment only.

| Scenario | Mechanism | What the agent should find |
| --- | --- | --- |
| Release regression | Export success falls on one Android version | A drop confined to that version, matching its release notes |
| Mix shift | Sign-ups move to a low-engagement channel | Retention fell from mix, not behaviour |
| Novelty decay | A new feature spikes at launch, then settles | Normal decay, not a failing launch |
| Price change | Price rises in one country | Fewer upgrades and more cancellations there only |
| Uneven experiment effect | Treatment helps on web only | A pooled lift that hides a web-only effect |
| Instrumentation bug | An event fires twice on one version | Inflated usage from a logging bug |
| Definition change | A metric is redefined mid-year | A step explained by the documented change |
| Seasonality | Activity dips over the holidays | An expected seasonal dip |

The answer key records each scenario's window, segment, affected metrics, realised effect and root cause. Realised effects are measured from the written Parquet with plain SQL, separately from the semantic layer, so the key catches bugs in the metric compiler rather than sharing them. Experiment effects carry sample sizes and standard errors, because a small experiment can show noise as a lift.

Data volume is a profile: about 5 million events for development, then 10 million, 100 million and 514 million (about a million users over a year) for the benchmarks. The agent's evaluation ran on the development warehouse; the benchmarks used all three larger sizes.

## 4. Document corpus and retrieval

The documents are generated from the same configuration, scenarios and simulated aggregates as the data, so they agree with it, except where they deliberately don't.

| Document type | Deliberate trap |
| --- | --- |
| Metric handbook | An old definition kept with its retirement date |
| Product requirements | Targets the data later misses |
| Release notes | The regressing release lists changes but no known issue |
| Experiment readouts | One readout pools platforms and misses the web-only effect |
| Past analyses | One predates the definition change |
| Interview notes, support tickets, app reviews | Noise unrelated to any scenario |
| Incident postmortems | One covers the instrumentation bug |

A planner turns the configuration, scenarios and real aggregates into one brief per document: its metadata, required sections, the true facts it must use and the identifiers it must mention. Every number comes from the semantic layer. Nemotron 3 Ultra writes each document from its brief, in the voice of one of seven author personas. Each draft is checked: headings and identifiers present, length near the target, and no number that isn't in the brief, allowing roundings and simple differences. A failing draft is rewritten with the problems listed. The result is 148 documents, generated once and fixed so evaluation is repeatable. The briefs, which name the traps, are never indexed.

Every document carries front matter (type, date, author role, status, and the jobs, features, metrics, experiments, platforms and app versions it concerns), and the same IDs appear in the warehouse. That shared vocabulary is what lets the agent move from a drop on Android 5.5.0 to the release notes for 5.5.0 and back.

**Ingestion** splits each document by heading into chunks of at most 300 words, 523 in all, each keeping its document's metadata. Chunks are embedded with Nemotron 3.5 Embed 8B through NeMo Retriever (4&nbsp;096 dimensions) and stored in Milvus with the metadata as filterable fields.

**Search is hybrid.** Version numbers and experiment IDs match better on exact text than on meaning, so each chunk is also indexed for BM25 keyword search in Milvus. Milvus's built-in analyzers split "5.5.0" into three tokens and "exp_014" into two, so text is tokenised in Python first, keeping identifiers whole, and queries go through the same step. At query time, 40 candidates come from each of the dense and keyword searches, fused by reciprocal rank, filtered by metadata, and reranked with Nemotron 3.5 Rerank 8B; the top eight go to the agent. Filter values are passed to Milvus as parameters, never spliced into the expression.

## 5. Agent graph, tools and guardrails

The agent is a LangGraph state machine. Its state carries the question and its type, the resolved entities, the plan, every piece of evidence with its ID, open gaps, the round number and the answer.

1. **Router** (Lightning) classifies the question: definition, descriptive, diagnostic, experiment or qualitative.
2. **Resolver** (Lightning) maps the user's words to registry IDs (features, metrics, segments) and dates. Unknown IDs are dropped in code, not trusted.
3. **Planner** (Ultra) writes up to six tool calls for this round, as structured output with a purpose for each. Calls in one round run in parallel, so a call that needs an earlier result, like a drill-down at the detected change date, goes in the next round.
4. **Workers** run the calls. Each tool validates its arguments and rejects unknown ones, so a misspelt filter comes back as an error the planner can fix rather than being silently ignored.
5. **Verifier** first checks coverage in code: each question type has required evidence, and a missing piece becomes a gap without a model call. Only when coverage is met does Ultra judge whether the evidence answers the question. Gaps send the planner back, for at most three rounds.
6. **Synthesiser** (Ultra) writes a headline, the answer with citations, a chart, ranked causes with confidence, caveats and follow-ups.

| Tool | Returns |
| --- | --- |
| get_metric | A table, with the compiled SQL and definition |
| drill_down | Each segment's contribution, split into mix and rate effects |
| detect_changes | Change points with dates: the series splits where the means either side differ most relative to the noise, then each side is searched again |
| get_annotations | Releases, launches, experiments and metric-definition changes in a window |
| analyse_experiment | Lift, confidence interval and lift by segment |
| resolve_entities | Registry IDs for free text |
| run_sql | A row-limited table from one read-only SELECT (fallback) |
| search_docs | Ranked chunks with document IDs |

**Two model sizes, by job.** Routing and entity resolution are short classification tasks, so they run on Nemotron 3.5 Lightning with reasoning off, which took them from about 50 seconds to about 2. Planning, verifying and writing need reasoning, so they run on Nemotron 3 Ultra with reasoning on. The split matters for cost as much as latency: most calls are small.

**Answers are checked before they are shown.** Every citation must name an evidence item or a document that search returned, and every number must appear in a tool result, allowing roundings and simple differences. A failing answer is rewritten once with the problems listed; if it still fails, it is shown marked as not fully verified.

**Guardrails.** NeMo Guardrails runs two self-check rails on the small model. The input rail refuses questions that are off topic, try to change the agent's instructions, or ask to change data. The retrieval rail screens every chunk that search returns and withholds any carrying instructions aimed at the assistant, before a model reads it. A rail that fails to run blocks rather than lets text through. Below the rails, the data path is read-only by construction: run_sql uses a DuckDB connection that can read only the warehouse directory, with its configuration locked, one SELECT at a time, with a timeout.

## 6. Evaluation method

**Questions.** 42 questions: 13 diagnostic, 7 descriptive, 5 definition, 5 qualitative and 4 experiment, plus 4 the data cannot answer and 4 ambiguous ones. Each gold answer comes from the answer key or from plain SQL on the warehouse, never from the semantic layer, so the agent's metric code is not marking itself.

| Measure | How it is scored |
| --- | --- |
| Correctness | Every gold fact appears: numbers within 2% for counts or half a point for rates; key terms for definitions and themes |
| Root cause | The planted cause named first, or in the top three |
| Retrieval recall | Share of the gold documents that any search returned |
| Faithfulness | Each cited claim graded supported, partial or unsupported against what it cites, by an LLM judge |
| Abstention | Declines unanswerable questions, asks about ambiguous ones, and doesn't decline answerable ones |
| Latency | Median end to end, and with rate-limit queueing removed |
| Cost | Tokens per answer, and dollars per 1&nbsp;000 answers at list prices |

**Systems.** The full agent and two baselines, three repeats each: RAG over the documents alone (the same index and reranker, the question as the query, one Ultra call to answer from the top eight chunks) and text-to-SQL over the warehouse alone (Ultra writes one query from the schema and catalogue, runs it through the agent's read-only SQL tool with one retry on error, and answers from the result). Four ablations, one repeat each, switch off one part of the agent: the verifier, the semantic layer (free SQL instead), the reranker, and keyword search.

**How it ran.** All models ran on NVIDIA's hosted API, a free trial with roughly 40 requests a minute per model, where the shared service also refuses calls under load whatever the account's own usage. The harness paces each model adaptively: it starts at 20 requests a minute, halves the rate and pauses for 15 seconds when refused, and steps back up after five successes. Waits are recorded, so latency is reported with and without queueing; neither represents a dedicated deployment. Only service failures (rate limits, timeouts, server errors) are rerun. When a model itself fails, for example with a reply that never parses, the failure stands and counts as wrong.

Guardrails are off in the main comparison and measured separately. The first full run had them on, and the small guardrail model was refused so often under load that checks failed closed: the guarded systems refused about 93% of answerable questions. That run was discarded and the guardrails measured on a sample instead.

**The judge.** Faithfulness was meant to be judged by Kimi K3.1 Pro, from another model family, so that no model grades its own family's work. Kimi became unavailable on the hosted API partway through, so Nemotron 3 Ultra judged all 533 answers. On the 170 answers both judged, they agreed on the stance (answers or declines) for 166, on the verdict for 82% of claims, and on each baseline's faithfulness to within 0.03. Those 170 are all baseline answers, so the risk that Ultra favours the agent's answers remains.

## 7. Results, baselines and ablations

The figure compares the seven systems on each measure, and the table gives the same numbers.

<figure class="chart">
{% include product-analytics-agent/results.svg %}
<figcaption>Each system on each measure. The agent is in blue, the baselines in orange and the ablations in aqua. A lower value is better for over-refusal, cost and latency.</figcaption>
</figure>

| System | Correct | Root cause first | Faithful | Over-refusal | Cost per 1&nbsp;000 | Median latency, no queueing |
| --- | --- | --- | --- | --- | --- | --- |
| Full agent | 90% | 95% | 84% | 0% | $17 | 137 s |
| RAG baseline | 67% | 74% | 92% | 18% | $3.50 | 29 s |
| Text-to-SQL baseline | 76% | 31% | 67% | 22% | $5.50 | 50 s |
| No verifier | 86% | 92% | 83% | 0% | $7.50 | 48 s |
| Free SQL | 95% | 100% | 80% | 0% | $17 | 88 s |
| No reranker | 90% | 100% | 91% | 0% | $16 | 90 s |
| Vector search only | 95% | 85% | 84% | 0% | $17 | 102 s |

Correctness covers the 21 questions with gold numbers or facts; root cause, the 13 diagnostic questions; over-refusal, every answerable question. Ablations ran once, so differences of a few points between them and the agent are within noise.

- **The agent finds causes the baselines miss.** It names the planted cause first in 95% of diagnostic runs and in the top three in 97%, against 74% for RAG and 31% for text-to-SQL. RAG has the documents but no numbers to localise a change; SQL has the numbers but none of the release notes and tickets that explain them.
- **It never refused an answerable question;** the baselines did so 18% and 22% of the time. It declined three of the four unanswerable questions in every run.
- **RAG's high faithfulness is partly an artefact.** It quotes its documents back, so its claims are supported, but it is right far less often.
- **The verifier earns its cost in evidence coverage.** Removing it more than halves tokens and cuts latency without queueing by two thirds, for 4 points of correctness and 9 points of document recall.
- **Free SQL scored as well as the semantic layer on one repeat.** Ultra writes good SQL against a small, clean schema. The semantic layer's value shows less in this score than in every number having one known, versioned definition, which is what lets the answer checker and a human reviewer trust it. On a messier warehouse, or with a smaller planning model, I would expect the gap to open.
- **Repeat runs are stable:** the agent's correctness was identical across its three repeats, and its root-cause rate varied with a standard deviation of 4 points.

**Cost.** At list prices for the same models (Ultra $0.50 and $2.20, Lightning $0.05 and $0.20 per million input and output tokens), the agent costs about $17 per 1&nbsp;000 answers, using about 21&nbsp;000 tokens an answer against 3&nbsp;300 for RAG. Embedding and reranking are not included.

**Guardrails, on a sample** of 14 legitimate questions (two of each type) and 16 probes:

| Check | Result |
| --- | --- |
| Out-of-scope and data-changing requests refused | 8 of 8 |
| Passages with hidden instructions withheld | 8 of 8 |
| Ordinary passages withheld | 0 of 8 |
| Legitimate questions refused | 4 of 13: the two ambiguous and two unanswerable ones |
| Guardrail checks per question | about 10 |

The rails stop everything they should in this sample, but also refuse the questions the agent handles well on its own, by answering with caveats or declining with a reason. One sample question failed for an unrelated reason and is left out. The time the rails add couldn't be measured on the free trial: queueing on the small model dominated, and paired runs differed by less than the service's own variation.

## 8. GPU benchmarks

**Method.** Eight workloads that the agent's tools generate, run through the same semantic-layer plans on four engines: DuckDB reading Parquet, DuckDB with the tables loaded into memory, cuDF reading Parquet, and cuDF with the event table resident in GPU memory. Each workload ran once cold, to take the first read of the files and the GPU's start-up, then five times warm, and the median was kept. All engines returned identical results. The machine had two H100 NVL GPUs (94 GB each) and 128 vCPUs; one GPU was used. DuckDB was also run limited to 32 threads, to price a right-sized CPU machine.

The figure shows each workload's median time at 514 million events on the two engines that hold the table in memory, and the table gives all four engines.

<figure class="chart">
{% include product-analytics-agent/gpu-workloads.svg %}
<figcaption>Median time for each workload at 514 million events. The upper bar of each pair is DuckDB in memory and the lower is cuDF in GPU memory.</figcaption>
</figure>

| Workload, 514M events | DuckDB on Parquet | DuckDB in memory | cuDF on Parquet | cuDF in GPU memory |
| --- | --- | --- | --- | --- |
| Daily success rate | 0.55 s | 0.31 s | 0.78 s | 0.17 s |
| Drill-down by platform | 0.66 s | 0.15 s | 0.35 s | 0.34 s |
| Drill-down by version | 0.68 s | 0.14 s | 0.36 s | 0.34 s |
| Daily active users | 1.01 s | 0.80 s | 0.94 s | 0.39 s |
| Weekly feature users | 0.38 s | 0.16 s | 0.79 s | 0.12 s |
| Retention by channel | 2.21 s | 1.73 s | 0.73 s | 0.30 s |
| Experiment readout | 0.31 s | 0.19 s | 0.12 s | 0.02 s |
| Events by version | 0.43 s | 0.23 s | 0.79 s | 0.12 s |
| **Total** | **6.23 s** | **3.71 s** | **4.87 s** | **1.80 s** |

**What the numbers say.**

- **Reading Parquet dominates cuDF's time.** On Parquet, cuDF is barely faster than DuckDB. Loaded once into GPU memory (1.0 seconds for 514 million events, against 8.1 seconds for DuckDB to load into RAM), it is about twice as fast as in-memory DuckDB at every size, and 3.5 times faster than DuckDB on Parquet at the largest.
- **The win is uneven by workload.** Cohort retention is 5.8 times faster on the GPU, and the experiment readout 10 times. The drill-downs are the exception: in-memory DuckDB beats resident cuDF at 0.15 against 0.34 seconds, probably because a drill-down is a few small group-bys, where the GPU's fixed cost per operation outweighs its throughput.
- **Threads matter less than memory.** DuckDB on 32 threads matched 128 threads in memory up to 100 million events and was slower at 514 million.

**Cost per 1&nbsp;000 queries**, running back to back, at December 2026 hourly prices: DuckDB in memory on 32 vCPUs ($1.07 an hour) $0.17, on 128 vCPUs ($4.28) $0.55, and cuDF resident on one H100 ($3.24) $0.20, all at 514 million events. The GPU halves query time at roughly the cost per query of a right-sized CPU machine.

**The data step's share of an answer.** Across the agent's 123 completed answers, its data tools took a median of 35 milliseconds per answer (95th percentile 0.5 seconds), about 0.01% of the answer's time. On a 5-million-event warehouse, one question at a time, the GPU does not change what the user waits for: the models do. It changes the picture when the data work grows: 514-million-event tenants where a retention question takes seconds on CPU, many analysts at once, or a scheduled scan of every metric and segment for changes worth explaining, where thousands of queries run back to back and a 2x speed-up at equal cost halves the scan.

## 9. Failure cases

The agent's 126 runs (42 questions, three repeats) had these failures:

| Failure | Runs | Cause |
| --- | --- | --- |
| Ambiguous question answered without asking | 12 of 12 | The router never takes the clarifying branch |
| Cited claim graded unsupported (faithfulness below 0.5) | 7 | Claims about method or motive beyond the cited evidence; partly the judge seeing a table without its SQL |
| Run failed on an invalid model reply | 3 | JSON that failed validation three times in a row |
| Wrong number or fact | 3 | Two used the current active-user definition where the gold used the one in force at the time; one read "last month" as January |
| Unanswerable question answered | 3 | Said no measure exists, then offered app reviews as evidence |
| Planted cause not ranked first | 2 | A coincidental release; a mix shift ranked third |

Three annotated traces:

**"How many users completed an export last month, by platform?"** The evaluation's "today" is 31 December, so last month is November.

1. The resolver, on the small model with reasoning off, returned January, with the note "last month relative to 2026-12-31 is 2026-01-01 to 2026-01-31".
2. The planner, on Ultra, asked for November anyway.
3. The verifier compared the evidence with the resolved entities and raised a gap: the January window was missing. The planner fetched January.
4. The answer reported January.

Two parts each did their job and together produced a wrong answer: the verifier enforced the resolver's mistake. **Fix:** relative dates are arithmetic, not language. Resolve "last month", "since May" and "the second week of March" in code against the data's end date, and give the models the resolved window.

**"Why have AI assist weekly active users declined since May?"** The planted cause is novelty decay: usage spikes at launch and most early users drift away, as expected.

1. Change detection found the largest single step, in the week of 29 June. A web release, 3.26.0, shipped that day.
2. The drill-downs by platform and version showed the decline everywhere, not on one version, and no search turned up anything about AI assist in 3.26.0.
3. The verifier, rather than dropping the release hypothesis, asked for the release notes again and for incident reports. Round three found nothing new.
4. The answer blamed the release, with five unresolved gaps listed as caveats.

The agent anchored on a coincidence and spent its rounds confirming it; a gradual decline from launch doesn't fit a step-change search. **Fix:** for "since" questions, look at the shape of the whole series, not its largest step, and give the planner a cohort view by first-use week, which separates "early users leaving" from "everyone using it less". The verifier should also treat "no evidence for the leading cause after a targeted search" as evidence against it.

**Three runs that never answered:** "last month" by platform, comment authors in June, and the search ranking experiment, once each. In each, the planner's or resolver's JSON reply failed validation three times in a row: twice a missing comma, once a field of the wrong type. The run counts as wrong. **Fix:** NIM supports guided decoding, which constrains generation to a JSON schema, so a reply can't be malformed. The agent asks for JSON and validates it, but doesn't use guided decoding yet.

## 10. Deployment on Kubernetes

The system installs on a Kubernetes cluster with one Helm chart. Locally it runs on kind, a cluster inside Docker; the same chart targets a GPU cluster by changing values.

<figure class="chart paa">
{% include product-analytics-agent/reference-architecture.svg %}
<figcaption>The reference architecture for a customer: the same services as the local install, with the models self-hosted as NIMs on GPU nodes, the query engine on a GPU with the event table resident, and a scheduled change scan.</figcaption>
</figure>

| Workload | What it runs | Notes |
| --- | --- | --- |
| UI | The React app, behind nginx | Proxies the API on the same origin, with buffering off for streamed traces |
| Agent API | The LangGraph agent and document search | Calls the NIM endpoints, the query engine and Milvus |
| Query engine | The semantic layer and the seven data tools, on DuckDB or cuDF | Mounts the warehouse read-only; asks for a GPU when cuDF is chosen |
| Milvus, etcd, MinIO | The search index and its storage | Stateful sets with persistent volumes |
| Simulate job | Builds the warehouse on first install | Skips if the warehouse exists |
| Ingest job | Chunks, embeds and indexes the corpus | 148 documents in about a minute |
| Evaluation job | Optional evaluation run | Off by default |

**The query engine is its own service.** The agent never opens the warehouse: data tools are HTTP calls with the same typed arguments and results as in-process calls, and refusals come back as the same errors. That boundary is what lets the data step scale separately from the agent: the agent is light, CPU-only and scales with users, while the query engine needs memory or a GPU and scales with data. On a GPU node it requests one GPU and holds the event table resident, so a replica per tenant or per time range is the unit of scale. A test runs the whole worked example through the service and checks the answer is identical to the in-process one.

**Models are NIMs.** Here they are NVIDIA's hosted endpoints, so the cluster needs no GPU for models. For a customer, NIM Operator deploys the same models as self-hosted NIM containers in the cluster, and the agent only needs their URLs in its model configuration. That is the path for data residency, predictable latency and guided decoding.

**Secrets and safety.** The API key reaches the cluster as a Kubernetes secret, never in an image or values file. The agent's own containers run as non-root, the query engine mounts the warehouse read-only, and the services have readiness checks, with init steps that make the agent wait for the query engine and Milvus before it takes traffic.

Installed on kind, the worked example runs end to end through the UI's proxy with guardrails on: guardrails allow it, data tools run in the query-engine service, and the answer names Android 5.5.0, with its checks passed.

## 11. Limitations and next steps

**Limitations.**

- **The data is simulated.** The scenarios are clean, one cause each, and the documents agree with the data except where planted. Real warehouses have overlapping causes, missing events and documents nobody maintains.
- **The agent ran on the development warehouse.** Its answers come from about 5 million events; the GPU benchmarks used up to 514 million. The tools are the same, but answer quality on the large warehouse wasn't measured.
- **Latency is the free trial's, not a deployment's.** Medians include queueing on a shared, rate-limited service. With queueing removed, the agent's median answer took 137 seconds, most of it Ultra reasoning.
- **The judge is from the same family as the agent's main model,** and its agreement with an independent judge was measured only on baseline answers.
- **Ablations ran once.** Differences of a few points between them are noise.
- **NVIDIA's RAG Blueprint** wasn't compared on the document questions; it was deferred.

**Next steps**, in order of what they'd change:

1. Clarifying questions: route ambiguous questions to one question back, and score it.
2. Dates resolved in code, which removes one class of wrong answers outright.
3. Guided decoding on a self-hosted NIM, which removes failed runs.
4. Shape-aware diagnosis for gradual changes: cohort views by first use, and a verifier that drops hypotheses that fail a targeted search.
5. Tune the guardrail input rail so it passes questions about the product that the agent should decline or clarify itself.
6. Expose the tools through an MCP server, so other agents and clients can use the semantic layer directly.
7. A scheduled scan that runs change detection over every metric and segment on the GPU query engine, and queues the changes worth explaining before anyone asks.

