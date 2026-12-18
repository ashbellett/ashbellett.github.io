---
layout: page
title: Contextual Bandits
description: "Thompson sampling with Gaussian processes for a contextual bandit whose rewards change without warning."
permalink: /projects/contextual-bandits
math: true
---

{%- comment -%}
The report from github.com/ashbellett/contextual-bandits, docs/report.html,
written like a note. README.md says how its figures were made to fit the site.
{%- endcomment %}

# Contextual bandits with Gaussian-process rewards

An agent repeatedly sees a context, picks one of several arms and observes a noisy reward. It never sees the reward curves; it learns them with one Gaussian process per arm and chooses arms by Thompson sampling. The second experiment changes the curves twice without warning. The code is on [GitHub](https://github.com/ashbellett/contextual-bandits).

## Method

1. A context $$x$$ is drawn uniformly from $$\left[0,1\right].$$
2. For each arm $$a,$$ the agent draws one sample of the arm's mean reward $$\mu_a\left(x\right)$$ from its Gaussian-process posterior, and pulls the arm with the largest sample.
3. It observes $$r=\mu_a\left(x\right)+\varepsilon$$ with $$\varepsilon\sim\mathcal{N}\left(0,\sigma^2\right)$$ and adds $$\left(x,r\right)$$ to that arm's data.
4. Regret for the round is $$\max_{a'}\mu_{a'}\left(x\right)-\mu_a\left(x\right),$$ the expected reward lost by not pulling the best arm for this context.

Each Gaussian process uses a Matérn-5/2 kernel whose signal variance, length scale and noise variance are learned by maximising the marginal likelihood. Under change points, a sliding window keeps only the observations from recent rounds, so arms that have not been pulled lately become uncertain again and get re-explored.

## Stationary environment

The reward curves never change and every observation is kept. Regret should grow quickly while the agent explores and then flatten out (sub-linear growth) once it has learned which arm is best where.

| Result | Value |
|---|---|
| Cumulative regret after 1000 rounds | 13.7 ± 2.2 |
| Expected regret of a uniformly random policy | 283 |
| Mean regret per round over the last 100 rounds | 0.002 |
| Contexts where the learned best arm is optimal | 97% |

| Setting | Value |
|---|---|
| Arms | 3 |
| Rounds | 1000 |
| Change points | none |
| Reward noise $$\sigma$$ | 0.1 |
| Sliding window | none (all history) |
| Hyperparameter refit | every 25 pulls of an arm |
| Replications | 30 |

<figure class="chart">
{% include contextual-bandits/stationary-regret.svg %}
<figcaption>Cumulative regret averaged over 30 replications; the band is a 95% confidence interval for the mean.</figcaption>
</figure>

<figure class="chart">
{% include contextual-bandits/stationary-best-arm.svg %}
<figcaption>Optimal arm at each context in the final regime, compared with the arm whose posterior mean (averaged over replications) is highest.</figcaption>
</figure>

<figure class="chart">
{% include contextual-bandits/stationary-posterior.svg %}
<figcaption>Posterior of each arm's mean reward at the end of one replication, with the observations it is conditioned on. Arms are sampled where they look best, so the posterior is tight there and wide elsewhere.</figcaption>
</figure>

## Piecewise-stationary environment

Every arm's reward curve is replaced at rounds 1000 and 2000. The agent only conditions on the last 200 rounds, so it forgets the old curves and recovers after each change. Forgetting also costs a little regret between changes, so cumulative regret keeps growing slowly instead of flattening.

| Result | Value |
|---|---|
| Cumulative regret after 3000 rounds | 105.5 ± 2.7 |
| Expected regret of a uniformly random policy | 933 |
| Mean regret per round over the last 300 rounds | 0.019 |
| Contexts where the learned best arm is optimal | 96% |

| Setting | Value |
|---|---|
| Arms | 3 |
| Rounds | 3000 |
| Change points | 1000, 2000 |
| Reward noise $$\sigma$$ | 0.1 |
| Sliding window | 200 rounds |
| Hyperparameter refit | every 25 pulls of an arm |
| Replications | 30 |

<figure class="chart">
{% include contextual-bandits/piecewise-regret.svg %}
<figcaption>Cumulative regret averaged over 30 replications; the band is a 95% confidence interval for the mean.</figcaption>
</figure>

<figure class="chart">
{% include contextual-bandits/piecewise-best-arm.svg %}
<figcaption>Optimal arm at each context in the final regime, compared with the arm whose posterior mean (averaged over replications) is highest.</figcaption>
</figure>

<figure class="chart">
{% include contextual-bandits/piecewise-posterior.svg %}
<figcaption>Posterior of each arm's mean reward at the end of one replication, with the observations it is conditioned on. Arms are sampled where they look best, so the posterior is tight there and wide elsewhere.</figcaption>
</figure>
