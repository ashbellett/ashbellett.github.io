---
layout: page
title: Product Analytics Agent
description: "An agent that answers product questions from event data and documents, on NVIDIA NIM, NeMo Retriever and RAPIDS cuDF."
permalink: /projects/product-analytics-agent
---

{%- comment -%}
The short post. The interactive figures are bundles built in the project's
private repository and copied to assets/js/product-analytics-agent, with their
data in assets/data/product-analytics-agent; README.md says how. Each figure's
static table or list is what shows without JavaScript.
{%- endcomment -%}
{%- assign build = site.time | date: "%s" -%}
{%- assign data = "/assets/data/product-analytics-agent/" | relative_url -%}
{%- assign js = "/assets/js/product-analytics-agent/" | relative_url %}

# Product Analytics Agent

An agent that answers a product team's questions in plain English, from the product's event data and its documents together, with every number traced to a query and every claim to a source. It runs on NVIDIA NIM models, NeMo Retriever and RAPIDS cuDF, and I scored it against an answer key rather than by eye. The [technical deep dive]({{ '/projects/product-analytics-agent/deep-dive' | relative_url }}) has the details.

## The question every product team asks

A product manager opens the weekly dashboard and sees that export success, the share of attempted exports that finish, fell in the second week of March. The question is simple: *why?* The answer decides whether an engineer rolls back a release today, a designer revisits a flow next sprint, or nobody does anything because the drop is noise.

Every software company asks some version of this question every week, about sign-ups, retention, a feature's adoption or an experiment's result. The data to answer it usually exists. Getting to the answer is the slow part.

## Why it's slow today

The numbers live in a warehouse and the explanations live everywhere else.

Dashboards show *what* moved but rarely *why*: a chart of export success can't tell you that Android shipped a rewritten export pipeline the day before. Breaking the change down by platform, version or country needs SQL, which means a ticket in an analyst's queue and a wait of days. The context that explains the change is spread across release notes, support tickets, experiment readouts and old analyses in four different tools, and half of it is out of date.

So the person with the question either waits, or guesses from the dashboard. A tool that answers it well needs both halves: the metrics, computed correctly, and the documents, read critically, joined into one answer that shows its working.

## What the agent does

Here is a recorded run on that question. Step through it: the agent classifies the question, pins down which feature, metric and dates it means, then plans in rounds. The first round finds the day the rate changed, lists the releases and incidents around it, and searches the documents. The verifier notices that nothing has yet split the drop by segment and sends the planner back. The second round drills down by platform and by app version, and searches again for what the version changed.

<div class="paa" data-paa="trace" data-src="{{ data }}trace.json?v={{ build }}" markdown="1">
1. **Router:** a diagnostic question.
2. **Resolver:** feature `f_export`, metric `feature_success_rate`, 8 to 14 March 2026.
3. **Round 1:** change detection on daily export success; releases and incidents around it; a document search.
4. **Verifier:** no drill-down yet, so another round.
5. **Round 2:** drill-downs by platform and by app version; a second document search.
6. **Answer:** *Export success rate fell 6.2 percentage points starting 2026-03-12, driven almost entirely by Android 5.5.0 (released 2026-03-11), which introduced a regression in the rewritten export pipeline.*
</div>

The answer quantifies the drop, attributes 97.5% of it to Android and nearly all of that to version 5.5.0, and cites the release notes and two support tickets that describe the regression. Before it is shown, every number in it is checked against a tool result and every citation against the evidence; an answer that fails is rewritten with the problems listed. It also says what it can't know: the exact technical fault needs engineering logs it doesn't have.

## How it works

The agent is a LangGraph graph. A small, fast model routes the question and resolves its entities; a large reasoning model plans, verifies and writes. The planner can't write SQL for metrics: it calls tools that compile each metric from a semantic layer, so every number has one definition, and free SQL is a last resort in a read-only sandbox. Choose a question type to see which tools it must use and which it chose.

<div class="paa" data-paa="architecture" data-src="{{ data }}paths.json?v={{ build }}" markdown="1">
Question → guardrails → router → resolver → planner → tools (change detection, metrics, drill-downs, experiment analysis, annotations, read-only SQL, document search) → verifier, which can send the planner back → synthesiser → a checked answer. The data tools run in a query-engine service over the warehouse; document search runs over Milvus.
</div>

| Layer | NVIDIA component |
| --- | --- |
| Reasoning: planner, verifier, writer | Nemotron 3 Ultra 550B, as a NIM |
| Routing, entities and guardrails | Nemotron 3.5 Lightning 30B, as a NIM |
| Document embeddings and reranking | NeMo Retriever: Nemotron 3.5 Embed 8B and Rerank 8B |
| Metric queries on GPU | RAPIDS cuDF |
| Safety | NeMo Guardrails |
| Serving | Kubernetes, with NIM Operator for self-hosted models |

Documents are chunked and indexed in Milvus with both dense vectors and BM25, searched together and reranked. The whole system, including Milvus and the jobs that build its data, installs on a local Kubernetes cluster with one Helm command.

## Does it work?

Because the product, its users and its documents are all simulated, I planted the causes: a release regression, an experiment that only works for some users, a retention slide that is really a change in acquisition mix, and more. That turns evaluation into scoring. I wrote 42 questions across the five question types, plus questions the data can't answer and ambiguous ones, and ran each three times against the agent and two baselines: RAG over the documents alone, and text-to-SQL over the warehouse alone. Four ablations each switch off one part of the agent.

<div class="paa" data-paa="results" data-src="{{ data }}results.json?v={{ build }}" markdown="1">
| System | Correct | Root cause first | Faithful | Over-refusal | Cost per 1,000 answers |
| --- | --- | --- | --- | --- | --- |
| Full agent | 90% | 95% | 84% | 0% | $17 |
| RAG baseline | 67% | 74% | 92% | 18% | $3.50 |
| Text-to-SQL baseline | 76% | 31% | 67% | 22% | $5.50 |

</div>

The agent names the planted cause first in 95% of diagnostic runs, against 74% for RAG and 31% for text-to-SQL. Neither half alone is enough: RAG has the release notes but no numbers to localise a change, and SQL has the numbers but none of the documents that explain them. The agent also never refused a question it should have answered, where both baselines did about one time in five.

It isn't free. An answer uses five to six times the tokens of a baseline answer, roughly $17 per 1,000 answers at list prices. The verifier is the most expensive single part: without it, answers cost less than half as much and are slightly less often right, drawing on less of the evidence.

It also has clear gaps:

- **It never asks a clarifying question.** On ambiguous questions it picks one reading and answers with caveats.
- **On simple counts, text-to-SQL is better:** 100% against the agent's 76%, partly because the agent once read "last month" as January.
- **It answered one unanswerable question in every run** ("how many customers did we lose to competitors?"), saying no measure exists but offering two app reviews instead.

Faithfulness, whether each cited claim is supported by what it cites, was graded by a second model. NeMo Guardrails, run separately on a sample, refused all eight out-of-scope and data-changing requests, withheld all eight documents carrying hidden instructions, and let every answerable question through. It did refuse the ambiguous and unanswerable questions in the sample, which the agent should get to clarify or decline in its own words: tuning the input rail is the next job.

## What the GPU buys

The data step is where a GPU should help. I benchmarked eight of the agent's workloads (change detection, drill-downs, active users, cohort retention and an experiment readout) on DuckDB and on RAPIDS cuDF, at 10 million, 100 million and 514 million events, on an H100. Reading Parquet dominated cuDF's time, so the fastest setup keeps the event table resident in GPU memory: it loads 514 million events in about a second.

<div class="paa" data-paa="gpu" data-src="{{ data }}gpu.json?v={{ build }}" markdown="1">
| Events | DuckDB on Parquet | DuckDB in memory | cuDF on Parquet | cuDF in GPU memory |
| --- | --- | --- | --- | --- |
| 10M | 1.24 s | 0.63 s | 1.22 s | 0.31 s |
| 100M | 2.37 s | 1.23 s | 2.58 s | 0.60 s |
| 514M | 6.23 s | 3.71 s | 4.87 s | 1.80 s |

Total of the median times for eight workloads.
</div>

Resident in GPU memory, cuDF is about twice as fast as DuckDB in memory at every size, and three and a half times faster than DuckDB reading Parquet at 514 million events. Per query, a single H100 costs about the same as a right-sized CPU machine: around 20 cents per 1,000 queries at the largest size.

For this agent answering one question at a time, though, the data step isn't the bottleneck: its queries took a median of 35 milliseconds per answer, about 0.01% of the answer's time. The models are the latency. The GPU earns its place where the data work is heavier or more frequent: larger tenants, many analysts at once, or a scheduled scan of every metric and segment for changes worth explaining before anyone asks.

## What I'd tell a customer

The design is generic: any product whose users emit events plugs in through a config file that names its features, metrics and documents. For a customer deployment I'd start from this reference architecture and size it to their data and their users.

<figure class="chart paa">
{% include product-analytics-agent/reference-architecture.svg %}
<figcaption>A reference architecture for a customer deployment. The models and the query engine run on GPU nodes; the agent, search index and UI on CPU nodes. A smaller deployment keeps the same services and uses hosted NIM endpoints instead of its own GPUs.</figcaption>
</figure>

- **Small product, a few million events a month:** hosted NIM endpoints, DuckDB on a modest CPU machine and a standalone Milvus. No GPU of their own; the spend is tokens.
- **Growing product, hundreds of millions of events, a team of analysts:** the query engine on one GPU with the event table resident, because concurrent drill-downs and scheduled scans start to queue on CPU. Self-host the small routing and guardrail model with NIM Operator, where its volume of short calls can make a dedicated GPU cheaper than paying per token; keep the large reasoning model hosted.
- **Large enterprise, billions of events, many teams:** query-engine replicas on GPU nodes, each holding its tenant's or time range's data resident; self-hosted NIMs for every model on Kubernetes for data residency and predictable latency; Milvus in cluster mode with GPU indexing.

In every case, the first deliverable is the answer key: a set of questions the team already knows the answers to. It is what tells you whether the agent is good enough to trust, and which part to fix next.

The [technical deep dive]({{ '/projects/product-analytics-agent/deep-dive' | relative_url }}) covers the data model, simulator, retrieval, agent graph, evaluation method, full benchmarks, failure cases and deployment.

<script type="module" src="{{ js }}trace.js?v={{ build }}"></script>
<script type="module" src="{{ js }}architecture.js?v={{ build }}"></script>
<script type="module" src="{{ js }}results.js?v={{ build }}"></script>
<script type="module" src="{{ js }}gpu.js?v={{ build }}"></script>
