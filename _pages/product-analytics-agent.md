---
layout: page
title: Product Analytics Agent
description: "An agent that answers product questions from event data and documents, on NVIDIA NIM, NeMo Retriever and RAPIDS cuDF."
permalink: /projects/product-analytics-agent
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
The short post. Its charts are SVG files written in the project's
repository and copied to _includes/product-analytics-agent. The trace replay
is a bundle built there and copied to assets/js/product-analytics-agent, with
its data in assets/data/product-analytics-agent; assets/js/lazy-module.js
imports it when the reader scrolls near it, and its static list is what shows
until then and without JavaScript. README.md says how to update them.
{%- endcomment -%}
{%- assign build = site.time | date: "%s" -%}
{%- assign data = "/assets/data/product-analytics-agent/" | relative_url -%}
{%- assign js = "/assets/js/product-analytics-agent/" | relative_url %}

# Product Analytics Agent

Product Analytics Agent answers a product team's questions in plain English from the product's event data and its documents. Every number in an answer traces to a query and every claim to a source. It runs on NVIDIA NIM models, NeMo Retriever and RAPIDS cuDF. On 13 diagnostic questions with planted causes it named the cause first in 95% of runs, against 74% for retrieval over the documents alone and 31% for text-to-SQL alone. An answer uses about 21&nbsp;000 tokens, against 3&nbsp;300 to 4&nbsp;500 for the baselines, and took a median of 137 seconds. The [technical notes]({{ '/projects/product-analytics-agent/technical-notes' | relative_url }}) give more details.

## The problem

A product manager opens the weekly dashboard and sees that export success, the share of attempted exports that finish, fell in the second week of March. They need to know why. If a release caused the drop, an engineer rolls it back today. If a flow confuses people, a designer revisits it next sprint. If the drop is noise, nobody does anything.

Product teams ask this kind of question every week about sign-ups, retention, a feature's adoption or an experiment's result. The data to answer it is already collected, and most of the time goes on getting to it.

The dashboard shows that export success fell. It can't show that Android shipped a rewritten export pipeline the day before. Breaking the change down by platform, version or country needs SQL, which for most product managers means a ticket in an analyst's queue and a wait of days. The context that explains the change sits in release notes, support tickets, experiment readouts and old analyses, spread over several tools and partly out of date.

So the person with the question waits, or guesses from the dashboard. A tool that answers it needs the metrics computed correctly and the documents read critically, joined in one answer that shows its working.

## A worked example

The figure below replays a recorded run on the export question, one step at a time. The agent classifies the question, resolves which feature, metric and dates it means, then plans in rounds. In the first round it finds the day the rate changed, lists the releases and incidents around that day and searches the documents. The verifier then notices that nothing has split the drop by segment and sends the planner back. In the second round the agent drills down by platform and by app version, and searches again for what the version changed.

The result of each tool call is a piece of evidence, numbered E1 to E6 in the order the calls were made. The answer cites the evidence behind each claim by its number, and in the replay a citation such as E1 opens that result.

<div class="paa" data-paa="trace" data-src="{{ data }}trace.json?v={{ build }}" data-module="{{ js }}trace.js?v={{ build }}" markdown="1">
1. **Router:** a diagnostic question.
2. **Resolver:** feature `f_export`, metric `feature_success_rate`, 8 to 14 March 2026.
3. **Round 1:** change detection on daily export success; releases and incidents around it; a document search.
4. **Verifier:** no drill-down yet, so another round.
5. **Round 2:** drill-downs by platform and by app version; a second document search.
6. **Answer:** *Export success rate fell 6.2 percentage points starting 2026-03-12, driven almost entirely by Android 5.5.0 (released 2026-03-11), which introduced a regression in the rewritten export pipeline.*
</div>

The answer puts the drop at 6.2 percentage points from 12 March. It attributes 97.5% of the drop to Android and nearly all of that to version 5.5.0, and it cites the release notes and two support tickets that describe the regression. It also says what the agent can't know: the exact technical fault is in engineering logs the agent doesn't have.

Before an answer is shown, code checks every number in it against a tool result and every citation against the evidence. An answer that fails is rewritten once with the problems listed. If it fails again, it is shown marked as not fully verified.

## How it works

The agent is a LangGraph graph. A small, fast model routes the question and resolves its entities, and a large reasoning model plans, verifies and writes. The planner doesn't write SQL for metrics. It calls tools that compile each metric from a semantic layer, so every number has one definition. Free SQL is the fallback, and it runs in a read-only sandbox. The figure shows the graph and the services its tools run on.

<figure class="chart">
{% include product-analytics-agent/agent-graph.svg %}
<figcaption>The agent&rsquo;s graph. The planner calls tools, and the verifier either accepts their evidence or sends the planner back for another round. Lightning and Ultra are the two Nemotron models.</figcaption>
</figure>

{% callout key %}
Numbers come from tools. The models choose which tool to call, and the tool computes the metric from its one definition. Code then checks every number and citation in the answer against what the tools returned.
{% endcallout %}

The table lists the NVIDIA component at each layer.

| Layer | NVIDIA component |
| --- | --- |
| Reasoning: planner, verifier, writer | Nemotron 3 Ultra 550B, as a NIM |
| Routing, entities and guardrails | Nemotron 3.5 Lightning 30B, as a NIM |
| Document embeddings and reranking | NeMo Retriever: Nemotron 3.5 Embed 8B and Rerank 8B |
| Metric queries on GPU | RAPIDS cuDF |
| Safety | NeMo Guardrails |
| Serving | Kubernetes, with NIM Operator for self-hosted models |

Documents are chunked and indexed in Milvus with both dense vectors and BM25. A query runs both searches, and the results are fused and reranked. The whole system, including Milvus and the jobs that build its data, installs on a local Kubernetes cluster with one Helm command.

## Evaluation

The product, its users and its documents are all simulated, so I planted the causes. They include a release regression, an experiment that works only for some users, and a retention slide that is really a change in acquisition mix. Planting the causes gives every question a known answer to score against.

I wrote 42 questions: 34 across the five question types, 4 that the data can't answer and 4 that are ambiguous. Each ran three times against the agent and against two baselines, RAG over the documents alone and text-to-SQL over the warehouse alone. Four ablations each switch off one part of the agent, and each ran once.

{% callout method %}
Correctness is scored on the 21 questions whose answers are numbers or facts, root cause on the 13 diagnostic questions, and over-refusal on the 34 answerable ones. Faithfulness, whether each cited claim is supported by what it cites, was graded by Nemotron 3 Ultra, which is also the agent's reasoning model. Latency is the median with rate-limit queueing removed, on a shared free-trial API.
{% endcallout %}

The figure compares the agent with the baselines and the ablations on each measure, and the table gives the same numbers.

<figure class="chart">
{% include product-analytics-agent/results.svg %}
<figcaption>Each system on each measure. The agent is in blue, the baselines in orange and the ablations in aqua. A lower value is better for over-refusal, cost and latency.</figcaption>
</figure>

| System | Correct | Root cause first | Faithful | Over-refusal | Cost per 1&nbsp;000 answers | Median latency |
| --- | --- | --- | --- | --- | --- | --- |
| Full agent | 90% | 95% | 84% | 0% | $17 | 137 s |
| RAG baseline | 67% | 74% | 92% | 18% | $3.50 | 29 s |
| Text-to-SQL baseline | 76% | 31% | 67% | 22% | $5.50 | 50 s |
| No verifier | 86% | 92% | 83% | 0% | $7.50 | 48 s |
| Free SQL | 95% | 100% | 80% | 0% | $17 | 88 s |
| No reranker | 90% | 100% | 91% | 0% | $16 | 90 s |
| Vector search only | 95% | 85% | 84% | 0% | $17 | 102 s |

{% callout result %}
The agent named the planted cause first in 37 of 39 diagnostic runs (95%), against 29 for RAG (74%) and 12 for text-to-SQL (31%). Those are 13 questions run three times each.
{% endcallout %}

Each baseline has half of what a diagnosis needs. RAG has the release notes but no numbers to localise a change, and text-to-SQL has the numbers but none of the documents that explain them. The agent also refused none of the 34 answerable questions, where RAG refused 18% of the time and text-to-SQL 22%. RAG scores highest on faithfulness because it quotes its documents back, so its claims are supported, but it is right less often.

The agent's accuracy costs tokens and time. An answer uses about 21&nbsp;000 tokens, against 3&nbsp;300 for RAG and 4&nbsp;500 for text-to-SQL. At list prices that is about $17 per 1&nbsp;000 answers, against $3.50 and $5.50. Its median answer took 137 seconds, against 29 seconds for RAG and 50 seconds for text-to-SQL. The rate-limited trial API shaped these times, and a dedicated deployment was not measured.

The verifier is the most expensive single part. Without it an answer used about 9&nbsp;600 tokens and took 48 seconds. Document recall fell from 88% to 79%, and correctness from 90% to 86%, which is one question in 21 on a single run.

The other three ablations replace the semantic layer with free SQL, remove the reranker, and remove keyword search. Each scored within one question of the full agent on correctness, and two of them scored 95% against the agent's 90%. With one run each, the evaluation doesn't show that any of those three parts improves correctness.

I measured NeMo Guardrails separately on a sample, with the guardrails off in the main comparison. The rails refused all 8 out-of-scope and data-changing requests, withheld all 8 passages that carried hidden instructions and withheld none of the 8 ordinary passages. They also refused 4 of 13 legitimate questions, the two ambiguous and two unanswerable ones in the sample, which the agent should get to clarify or decline in its own words.

## Limitations

The agent never asks a clarifying question. In all 12 runs of the ambiguous questions it picked one reading and answered with caveats.

Text-to-SQL is better on simple counts. It got every descriptive question right, against 76% for the agent, which in one run read "last month" as January.

The agent answered one of the four unanswerable questions in every run. Asked how many customers were lost to competitors, it said that no measure exists and then offered two app reviews as evidence.

{% callout limitation %}
Every result here is on simulated data with one planted cause per scenario, from a warehouse of about 5 million events. Real warehouses have overlapping causes, missing events and documents nobody maintains, and none of that was tested.
{% endcallout %}

## GPU benchmarks

The data step is the part of the system that a GPU can speed up. I benchmarked eight of the agent's workloads, covering change detection, drill-downs, active users, cohort retention and an experiment readout, on DuckDB and on RAPIDS cuDF. Each ran at 10 million, 100 million and 514 million events on one H100, once cold and then five times warm, and I kept the median of the warm runs. Reading Parquet dominated cuDF's time, so the fastest setup keeps the event table resident in GPU memory, where 514 million events load in about a second. The figure shows the total time for the eight workloads on each engine at each size, and the table gives the same numbers.

<figure class="chart">
{% include product-analytics-agent/gpu.svg %}
<figcaption>Total of the median times for eight workloads on each engine. Each panel has its own scale. cuDF is in blue and DuckDB in orange, and the paler bars are the engines reading Parquet from disk.</figcaption>
</figure>

| Events | DuckDB on Parquet | DuckDB in memory | cuDF on Parquet | cuDF in GPU memory |
| --- | --- | --- | --- | --- |
| 10M | 1.24 s | 0.63 s | 1.22 s | 0.31 s |
| 100M | 2.37 s | 1.23 s | 2.58 s | 0.60 s |
| 514M | 6.23 s | 3.71 s | 4.87 s | 1.80 s |

With the table resident in GPU memory, cuDF is about twice as fast as DuckDB in memory at every size, and 3.5 times as fast as DuckDB reading Parquet at 514 million events. The gain is uneven across workloads. Against DuckDB in memory at 514 million events, cohort retention is 5.8 times faster on the GPU, while the drill-downs are slower there, at 0.34 seconds against 0.15 seconds. At December 2026 hourly prices and 514 million events, 1&nbsp;000 queries cost about $0.20 on one H100 and $0.17 on a 32-vCPU machine running DuckDB in memory.

For this agent answering one question at a time, the data step is not the bottleneck. Across 123 completed answers on the 5-million-event warehouse, its queries took a median of 35 ms per answer, about 0.03% of the 137-second median. The models account for nearly all of the wait. The GPU matters where the data work is heavier or more frequent: larger tenants, many analysts at once, or a scheduled scan of every metric and segment for changes worth explaining.

## Deployment

Nothing in the design is specific to the simulated product. A product whose users emit events plugs in through a config file that names its features, metrics and documents. For a customer deployment I'd start from the reference architecture below and size it to their data and their users.

<figure class="chart paa">
{% include product-analytics-agent/reference-architecture.svg %}
<figcaption>A reference architecture for a customer deployment. The models and the query engine run on GPU nodes, and the agent, the search index and the UI run on CPU nodes. A smaller deployment keeps the same services and uses hosted NIM endpoints in place of its own GPUs.</figcaption>
</figure>

The table gives a starting point at three sizes.

| Deployment | Models | Query engine and search |
| --- | --- | --- |
| Small product, a few million events a month | Hosted NIM endpoints | DuckDB on a modest CPU machine and a standalone Milvus |
| Growing product, hundreds of millions of events, a team of analysts | The small routing and guardrail model self-hosted with NIM Operator, the large reasoning model hosted | The query engine on one GPU with the event table resident |
| Large enterprise, billions of events, many teams | Every model self-hosted as a NIM on Kubernetes | Query-engine replicas on GPU nodes, each holding one tenant's or time range's data resident, and Milvus in cluster mode with GPU indexing |

The small deployment has no GPU of its own, and its spend is tokens. The growing one moves the query engine to a GPU because concurrent drill-downs and scheduled scans start to queue on CPU. It self-hosts the small model because that model's volume of short calls can make a dedicated GPU cheaper than paying per token. The large one self-hosts every model for data residency and predictable latency.

At every size I'd build the answer key first, a set of questions the team already knows the answers to. The scores on it say whether the agent is good enough to trust and which part to fix next.

## Next steps

These four address the failures above, and the technical notes list three more.

1. Route an ambiguous question to one clarifying question back to the user, and score it.
2. Resolve relative dates such as "last month" in code, which removes the January error.
3. Use guided decoding on a self-hosted NIM, so a model reply can't fail to parse. Three of the agent's 126 runs failed that way.
4. Tune the guardrail input rail so that it passes the questions the agent should clarify or decline itself.

The [technical notes]({{ '/projects/product-analytics-agent/technical-notes' | relative_url }}) give more details on the data model, the simulator, retrieval, the agent graph, the evaluation method, the full benchmarks, the failure cases and the deployment.

<script src="{{ '/assets/js/lazy-module.js' | relative_url }}?v={{ build }}" defer></script>
