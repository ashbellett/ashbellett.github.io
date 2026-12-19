---
layout: page
title: Contextual Bandits
description: "Contextual bandits with Gaussian processes for time-varying reward signals."
permalink: /projects/contextual-bandits
project: true
image:
  path: /assets/img/projects/contextual-bandits.jpg
  width: 640
  height: 360
  alt: "The posterior reward curve of two arms against their true curves"
twitter:
  card: summary_large_image
math: true
---

{%- comment -%}
The experiments in github.com/ashbellett/contextual-bandits. Every number is
from that repository's docs/results.json and every chart is one of its
docs/figures; README.md says how they get here.
{%- endcomment %}

# Contextual Bandits

A contextual bandit is a repeated choice among a few options, called arms, where a number seen before each choice changes which arm is best. This project simulates one whose rewards change twice without warning. The agent models each arm with a Gaussian process, chooses by Thompson sampling and forgets observations older than 200 rounds. Over 3&nbsp;000 rounds it lost 105.5 ± 2.7 in expected reward against always pulling the best arm. The same agent without forgetting lost 395.2 ± 19.8, and choosing uniformly at random loses 933. The code and the method notes are on [GitHub](https://github.com/ashbellett/contextual-bandits).

## The problem

In each round $$t$$ the environment draws a context $$x_t$$ uniformly from $$\left[0,1\right].$$ The agent pulls one of $$K=3$$ arms, $$a_t,$$ and observes the reward

$$r_t=\mu_{a_t}^{(t)}\left(x_t\right)+\varepsilon_t,\qquad\varepsilon_t\sim\mathcal{N}\left(0,\sigma^2\right),$$

with $$\sigma=0.1.$$ The function $$\mu_a^{(t)}$$ is arm $$a$$'s reward curve, its mean reward at each context in round $$t.$$ The agent sees the reward of the arm it pulled and learns nothing about the other two. A site that picks one of three offers for each visitor from one number it knows about them faces a problem of this shape, and a price change moves the curves.

Every reward curve is one oscillating function, shifted by a phase $$\varphi$$ and rescaled to run from 0 to 1 across the contexts:

$$g\left(x;\varphi\right)=u\sin u,\qquad u=10x+\varphi\tfrac{\pi}{2},$$

$$\mu_a^{(t)}\left(x\right)=\frac{g\left(x;\varphi\right)-\min_{x'}g\left(x';\varphi\right)}{\max_{x'}g\left(x';\varphi\right)-\min_{x'}g\left(x';\varphi\right)},\qquad\varphi=a+K\rho\left(t\right).$$

Here $$\rho\left(t\right)$$ is the number of change points at or before round $$t,$$ and a regime is the run of rounds between two change points. At a change point every arm's phase moves on by $$K,$$ so all three curves change at once, and the agent is not told. The figure shows the curves in the three regimes used here. In each regime the best arm changes five times across the contexts, so no single arm is a good choice everywhere.

<figure class="chart">
{% include contextual-bandits/reward-curves.svg %}
<figcaption>Each arm's reward curve in the three regimes. The strip under each panel marks the best arm at each context.</figcaption>
</figure>

Regret in a round is the expected reward lost by not pulling the best arm for that context, and cumulative regret is its sum:

$$\Delta_t=\max_a\mu_a^{(t)}\left(x_t\right)-\mu_{a_t}^{(t)}\left(x_t\right),\qquad R_T=\sum_{t=0}^{T-1}\Delta_t.$$

Regret uses the pulled arm's mean reward and leaves out the noise, so it is never negative. The best arm is judged under the curves in force in that round, which makes this dynamic regret when the curves change.

Two policies that learn nothing give a scale for $$R_T.$$ Pulling arms uniformly at random loses 0.28 to 0.33 a round, depending on the regime. Always pulling the arm with the highest average reward, the best policy that ignores the context, loses 0.25 to 0.30 a round. A policy that learns has regret that flattens while the curves stay fixed. Once the curves change no policy can keep it flat, and an agent is judged by how soon its regret flattens again.

## Method

The figure shows one round of the agent.

<figure class="chart">
{% include contextual-bandits/loop.svg %}
<figcaption>One round of the agent. The blue outline marks the step where it explores.</figcaption>
</figure>

### Reward model

The agent gives each arm its own Gaussian process, a distribution over functions, as its belief about that arm's reward curve:

$$\mu_a\sim\mathcal{GP}\left(m,k_\theta\right),\qquad k_\theta\left(x,x'\right)=s^2\left(1+\sqrt{5}\,d+\tfrac{5}{3}d^2\right)e^{-\sqrt{5}\,d},\qquad d=\frac{\left|x-x'\right|}{\ell}.$$

The prior mean is $$m=0.5,$$ the middle of the reward range, because a prior mean of zero would make an arm look bad wherever it has no observations. The kernel is the Matérn-5/2, whose functions are twice differentiable. That is smooth enough for these curves and assumes less than the squared-exponential kernel, whose functions are infinitely smooth.

The model takes each reward to be the curve plus normal noise of variance $$\tau^2.$$ Given the $$n$$ observations $$\left(X,\mathbf{y}\right)$$ of arm $$a,$$ the posterior of its mean reward at a context $$x$$ is normal with mean $$\bar\mu_a\left(x\right)$$ and variance $$v_a\left(x\right)$$:

$$\bar\mu_a\left(x\right)=m+\mathbf{k}\left(x\right)^\top\left(K+\tau^2I\right)^{-1}\left(\mathbf{y}-m\mathbf{1}\right),$$

$$v_a\left(x\right)=k_\theta\left(x,x\right)-\mathbf{k}\left(x\right)^\top\left(K+\tau^2I\right)^{-1}\mathbf{k}\left(x\right),$$

where $$K_{ij}=k_\theta\left(x_i,x_j\right)$$ and $$\mathbf{k}\left(x\right)_i=k_\theta\left(x,x_i\right)$$ (Rasmussen and Williams, 2006). This is the posterior of the curve. A new reward would vary by a further $$\tau^2,$$ which the agent leaves out because it compares mean rewards.

The three hyperparameters $$\theta=\left(s^2,\ell,\tau^2\right)$$ are set by maximising the marginal likelihood of the arm's observations. The agent refits them every 25 pulls of an arm, once the arm has ten observations in hand, and until then uses $$s^2=0.1,$$ $$\ell=0.2$$ and $$\tau^2=0.1.$$ Between refits each new observation updates the posterior exactly with the hyperparameters held fixed.

### Thompson sampling

In each round the agent draws one value per arm from that arm's posterior at the current context and pulls the arm with the largest draw (Russo et al., 2018):

$$\tilde\mu_a\sim\mathcal{N}\left(\bar\mu_a\left(x_t\right),v_a\left(x_t\right)\right),\qquad a_t=\arg\max_a\tilde\mu_a.$$

The choice depends on each posterior at $$x_t$$ alone, so one normal draw per arm is exact and no whole curve has to be sampled.

{% callout key %}
An arm the agent knows little about at the current context has a wide posterior, so its draw is sometimes the largest and the arm gets pulled. Each pull narrows the posterior there, and the draws settle on the arm with the highest mean. The agent explores in proportion to its uncertainty, with no exploration rate to set.
{% endcallout %}

For a bandit without contexts, Gaussian-process Thompson sampling has a regret bound of order $$\gamma_T\sqrt{T}$$ up to logarithmic factors, where $$\gamma_T$$ is the kernel's maximum information gain (Chowdhury and Gopalan, 2017). The bound assumes the hyperparameters are known and widens the posterior by a factor that grows slowly with $$t.$$ This agent has contexts, learns its hyperparameters from observations it chose itself and samples from the posterior as it is, so the bound does not cover it.

### Sliding window

A Gaussian process conditions on every observation it holds. After a change point the old observations describe curves that are gone, and the posterior stays confident about them. The agent therefore conditions arm $$a$$ in round $$t$$ on that arm's observations from the last $$W$$ rounds only,

$$\mathcal{D}_{a,t}=\left\{\left(x_s,r_s\right):a_s=a,\ t-W\le s<t\right\},$$

which carries the sliding window of Garivier and Moulines (2011) over to Gaussian processes, as Zhou and Shroff (2021) do.

The window counts rounds. Had it kept each arm's last $$W$$ pulls, an arm that looked bad before a change would stop being pulled, keep its old posterior and might never be tried again. Counted in rounds, an arm left alone for $$W$$ rounds has no observations, its posterior is the prior again and its draws are wide enough to win a pull.

The size of the window trades two costs. A short window forgets a change quickly and always works from few observations, so the agent goes on exploring while nothing changes. A long window learns the curves well and is slow to drop them. For a sliding-window bandit with $$\Upsilon_T$$ change points in $$T$$ rounds the two costs balance at a window of order $$\sqrt{T\log T/\Upsilon_T}$$ (Garivier and Moulines, 2011), which is 110 rounds for 3&nbsp;000 rounds and two change points. The main experiments use $$W=200,$$ and the last part of the results tries six sizes.

### Experiments

I ran the agent in two environments. In the stationary environment the curves stay in their first regime for 1&nbsp;000 rounds and the agent keeps every observation. In the piecewise-stationary environment the curves change at rounds 1&nbsp;000 and 2&nbsp;000 of 3&nbsp;000, and the agent uses the window. The table gives the settings.

| Setting | Stationary | Piecewise-stationary |
|---|---|---|
| Arms | 3 | 3 |
| Rounds | 1&nbsp;000 | 3&nbsp;000 |
| Change points | none | rounds 1&nbsp;000 and 2&nbsp;000 |
| Reward noise $$\sigma$$ | 0.1 | 0.1 |
| Window | none | 200 rounds |
| Hyperparameter refit | every 25 pulls of an arm | every 25 pulls of an arm |
| Replications | 30 | 30 |

Each comparison changes one thing about the agent, as the next table lists.

| Variant | What changes | Environment |
|---|---|---|
| Linear model | The kernel makes each reward curve a straight line in the context, a form of Thompson sampling with linear payoffs (Agrawal and Goyal, 2013) | Both |
| No context | The kernel makes an arm's mean reward the same at every context, as in a bandit without contexts | Both |
| Upper confidence bound | The arm pulled is the one with the largest $$\bar\mu_a\left(x_t\right)+2\sqrt{v_a\left(x_t\right)},$$ on the same posteriors (Srinivas et al., 2010; Krause and Ong, 2011) | Both |
| No window | The agent keeps every observation | Piecewise-stationary |
| Told the change points | The agent has no window and discards every observation at each change point, which no real agent could do | Piecewise-stationary |
| Window size | $$W$$ is 25, 50, 100, 200, 400 or 800 rounds | Both |

{% callout method %}
Every run has 30 replications, each with its own contexts, noise and draws from a fixed seed. A result is the mean over replications with a 95% confidence interval for that mean, 1.96 standard errors either side. Regret is computed from the true reward curves, which the agent never sees.
{% endcallout %}

## Results

### Stationary environment

The figure compares the agent with the two simpler reward models. The agent's cumulative regret after 1&nbsp;000 rounds was 13.7 ± 2.2, and 9.1 of it came in the first 100 rounds. Over the last 100 rounds it lost 0.002 a round. The linear model ended at 225.9 ± 7.8 and the agent with no context at 260.1 ± 3.2, against 283 for choosing uniformly at random. A straight line or a single number per arm can't follow curves whose best arm changes five times.

<figure class="chart">
{% include contextual-bandits/stationary-regret.svg %}
<figcaption>Cumulative regret in the stationary environment, as the mean of 30 replications. Each band is a 95% confidence interval for the mean, and the dashed line is the expected regret of choosing uniformly at random.</figcaption>
</figure>

The next figure shows what the agent knew at the end of one replication. Each arm's posterior is tight around the true curve where that arm is the best one, since that is where the agent pulls it, and wide where another arm is better. There the agent needs to know only that the arm is worse. Across all replications the arm with the highest posterior mean was the best arm at 97% of contexts.

<figure class="chart">
{% include contextual-bandits/stationary-posterior.svg %}
<figcaption>Each arm's posterior after the last round of one replication in the stationary environment, with the observations it rests on.</figcaption>
</figure>

The last comparison in this environment keeps the Gaussian processes and changes the rule that picks an arm. The upper confidence bound ended lower than Thompson sampling, at 9.9 ± 0.8 against 13.7 ± 2.2, a difference of 3.8 ± 2.4. Its replications also varied less. The largest final regret among the 30 was 16 for the upper confidence bound and 39 for Thompson sampling.

<figure class="chart">
{% include contextual-bandits/stationary-regret-rules.svg %}
<figcaption>Cumulative regret in the stationary environment for the two rules that pick an arm, on the same Gaussian processes. Each band is a 95% confidence interval for the mean of 30 replications.</figcaption>
</figure>

{% callout result %}
With fixed curves the upper confidence bound lost less than Thompson sampling, 9.9 ± 0.8 against 13.7 ± 2.2 over 1&nbsp;000 rounds. That is one environment and one width for the bound.
{% endcallout %}

The table gives each policy's cumulative regret and how often its learned best arm, the arm with the highest posterior mean, was the best arm.

| Policy | Cumulative regret after 1&nbsp;000 rounds | Contexts where the learned best arm is best |
|---|---|---|
| Thompson sampling, the agent | 13.7 ± 2.2 | 97% |
| Upper confidence bound | 9.9 ± 0.8 | 98% |
| Linear model | 225.9 ± 7.8 | 46% |
| No context | 260.1 ± 3.2 | 35% |
| Best policy that ignores the context | 250 expected | |
| Uniformly random | 283 expected | |

### Piecewise-stationary environment

The figure shows the agent with its 200-round window beside the same agent with no window and the one told the change points. After the change at round 1&nbsp;000 the windowed agent's regret climbs for about 200 rounds and flattens, and it ended at 105.5 ± 2.7. Without a window the agent ended at 395.2 ± 19.8, 3.7 times as much.

<figure class="chart">
{% include contextual-bandits/piecewise-regret.svg %}
<figcaption>Cumulative regret in the piecewise-stationary environment, as the mean of 30 replications. Each band is a 95% confidence interval for the mean.</figcaption>
</figure>

The table splits regret by regime. Without a window each change costs more than the last, 138.3 in the second regime and 243.2 in the third, because each leaves more old observations to outweigh. In the 200 rounds after the second change that agent lost 0.41 a round, which is worse than the 0.33 of choosing uniformly at random. Its posterior was confident about curves that had gone.

| Policy | Regime 1 | Regime 2 | Regime 3 | All 3&nbsp;000 rounds |
|---|---|---|---|---|
| Window of 200 rounds, the agent | 25.8 ± 1.2 | 39.5 ± 1.3 | 40.2 ± 2.2 | 105.5 ± 2.7 |
| No window | 13.7 ± 2.2 | 138.3 ± 4.7 | 243.2 ± 17.2 | 395.2 ± 19.8 |
| Told the change points | 13.7 ± 2.2 | 11.3 ± 1.6 | 10.4 ± 0.7 | 35.5 ± 2.7 |
| Upper confidence bound, window of 200 rounds | 26.8 ± 0.9 | 38.3 ± 1.5 | 37.8 ± 1.6 | 102.9 ± 2.4 |
| Linear model, window of 200 rounds | 257.7 ± 6.0 | 282.8 ± 15.4 | 302.0 ± 9.5 | 842.5 ± 18.5 |
| No context, window of 200 rounds | 267.4 ± 3.7 | 309.7 ± 3.4 | 316.7 ± 4.1 | 893.8 ± 7.1 |
| Uniformly random, expected | 283 | 317 | 333 | 933 |

The window has a price while nothing changes. In the first regime the windowed agent lost 25.8 ± 1.2 and the agent that keeps everything lost 13.7 ± 2.2. The agent told the change points ended at 35.5 ± 2.7, so about two thirds of the windowed agent's regret comes from not knowing when the curves change. With the same window the upper confidence bound ended at 102.9 ± 2.4, and its difference from Thompson sampling's 105.5 ± 2.7 is 2.6 ± 3.6, too small for 30 replications to separate.

{% callout result %}
A 200-round window cut the agent's regret over 3&nbsp;000 rounds and two changes from 395.2 ± 19.8 to 105.5 ± 2.7. An agent told when the curves changed lost 35.5 ± 2.7.
{% endcallout %}

The figure below shows the windowed agent's posteriors after the last round of one replication. Each arm rests on 55 to 89 observations where the stationary agent had 275 to 363, and the bands are wider wherever an arm has not been pulled lately.

<figure class="chart">
{% include contextual-bandits/piecewise-posterior.svg %}
<figcaption>Each arm's posterior after the last round of one replication in the piecewise-stationary environment, with the observations in its window.</figcaption>
</figure>

### Window size

The next figure shows regret per round over time for three window sizes and for no window. A window of 50 rounds recovers from a change within about 100 rounds and then loses 0.06 a round for as long as nothing changes. A window of 800 rounds loses 0.006 a round between changes and 0.23 a round over the 200 rounds after one.

<figure class="chart">
{% include contextual-bandits/window-regret-per-round.svg %}
<figcaption>Regret per round in the piecewise-stationary environment for three window sizes and no window, as the mean of 30 replications in bins of 50 rounds. Each band is a 95% confidence interval for the mean.</figcaption>
</figure>

The last figure and the table give cumulative regret for every size. In the piecewise-stationary environment regret is lowest at 200 rounds among the sizes tried, with 400 rounds close behind at 110.3 ± 3.2, a difference of 4.8 ± 4.2. Those sizes are two to four times the 110 rounds of the sliding-window order, and an order leaves out constant factors. In the stationary environment every window loses to keeping everything, and the loss shrinks as the window grows.

<figure class="chart">
{% include contextual-bandits/window-sweep.svg %}
<figcaption>Cumulative regret at the end of a run against window size, as the mean of 30 replications. Each bar through a point is a 95% confidence interval for the mean.</figcaption>
</figure>

| Window in rounds | Piecewise-stationary, 3&nbsp;000 rounds | Stationary, 1&nbsp;000 rounds |
|---|---|---|
| 25 | 335.6 ± 4.9 | 107.3 ± 2.5 |
| 50 | 203.2 ± 3.8 | 65.2 ± 1.7 |
| 100 | 132.5 ± 2.6 | 40.0 ± 1.4 |
| 200 | 105.5 ± 2.7 | 25.8 ± 1.2 |
| 400 | 110.3 ± 3.2 | 19.0 ± 2.0 |
| 800 | 151.9 ± 4.3 | 15.6 ± 2.2 |
| None | 395.2 ± 19.8 | 13.7 ± 2.2 |

## Limitations

{% callout limitation %}
Every result comes from one simulated environment with one family of reward curves, one noise level and a change every 1&nbsp;000 rounds. The curves were built to oscillate, so the linear model and the agent with no context fail by construction.
{% endcallout %}

- The context is one number, and the reward curves, the agent's code and every figure assume it.
- I chose the window of 200 rounds knowing the curves change every 1&nbsp;000 rounds. Without that knowledge the size is a guess.
- All three curves change at once and abruptly. A slow drift and a change to one arm were not tested.
- The upper confidence bound ran at one width, 2, so its lead over Thompson sampling in the stationary environment is for that width.
- The agent has no regret bound. The one for Gaussian-process Thompson sampling assumes known hyperparameters and no contexts.
- Exact Gaussian-process inference takes time cubic in an arm's observations. The window caps them at $$W,$$ and without one the cost grows with every round.
- The confidence intervals use the normal approximation on 30 replications.

## Next steps

- Detect each change from the rewards and restart then (Besson et al., 2022). The gap to close is the one between 105.5 and the 35.5 of the agent told the change points.
- Replace the window's hard cut with a kernel over time that discounts old observations smoothly (Bogunovic et al., 2016).
- Share observations between arms with a kernel over arms. These arms' curves are shifted copies of one function, and the agent learns each from scratch.
- Run contexts of more than one dimension, which needs new reward curves and a length scale per dimension.

## References

- Agrawal S. and Goyal N. Thompson sampling for contextual bandits with linear payoffs. *International Conference on Machine Learning*. 2013.
- Besson L., Kaufmann E., Maillard O. and Seznec J. Efficient change-point detection for tackling piecewise-stationary bandits. *Journal of Machine Learning Research*. 2022. 23(77):1-40.
- Bogunovic I., Scarlett J. and Cevher V. Time-varying Gaussian process bandit optimization. *International Conference on Artificial Intelligence and Statistics*. 2016. 51:314-323.
- Chowdhury S. R. and Gopalan A. On kernelized multi-armed bandits. *International Conference on Machine Learning*. 2017.
- Garivier A. and Moulines E. On upper-confidence bound policies for switching bandit problems. *Algorithmic Learning Theory*. 2011.
- Krause A. and Ong C. Contextual Gaussian process bandit optimization. *Advances in Neural Information Processing Systems*. 2011. 24.
- Rasmussen C. E. and Williams C. K. I. *Gaussian Processes for Machine Learning*. MIT Press. 2006.
- Russo D., Van Roy B., Kazerouni A., Osband I. and Wen Z. A tutorial on Thompson sampling. *Foundations and Trends in Machine Learning*. 2018. 11(1):1-96.
- Srinivas N., Krause A., Kakade S. M. and Seeger M. Gaussian process optimization in the bandit setting: no regret and experimental design. *International Conference on Machine Learning*. 2010.
- Zhou X. and Shroff N. No-regret algorithms for time-varying Bayesian optimization. *Conference on Information Sciences and Systems*. 2021.
