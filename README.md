# Ash Bellett

This is my personal website that contains notes on mathematics, science and engineering for data scientists.

## Prerequisites

Install [Ruby](https://www.ruby-lang.org/) 4.0, e.g. `brew install ruby` on macOS. CI builds with the exact version in `.ruby-version` (currently 4.0.10); any 4.0.x release works locally.

Install [Node.js](https://nodejs.org/) 26, e.g. `brew install node` on macOS, which renders the formulae. CI builds with the exact version in `.node-version` (currently 26.14.0); any 26.x release works locally.

## Installation

Install Ruby gems and KaTeX:

```bash
bundle install
npm ci
```

Run website locally at http://localhost:4000:

```bash
bundle exec jekyll serve
```

## Maths

Formulae are written in TeX between `$$` delimiters and converted to HTML when the site is built, using [KaTeX](https://katex.org/). No JavaScript is served. KaTeX is an npm package pinned to an exact version in `package.json`, and Dependabot opens a pull request for each new release. `_plugins/katex.rb` renders every formula in one Node process, and publishes the installed release's stylesheet as `assets/css/katex.css` and its woff2 fonts in `assets/css/fonts`, so they always match the rendered HTML.

Notes load the KaTeX stylesheet. Any other page with formulae needs `math: true` in its front matter, or each formula shows twice.

A formula KaTeX cannot parse is rendered as-is in red with the error in its `title` attribute. CI fails the build if any page contains one; locally, search `_site` for `katex-error`.

## Fonts

Body text uses [Source Serif 4](https://fonts.google.com/specimen/Source+Serif+4), self-hosted so no page requests a third-party host. `assets/fonts/source-serif-4-latin.woff2` is the variable (weight 400–700, optical size 8–60) latin subset served by Google Fonts. To update it, request `https://fonts.googleapis.com/css2?family=Source+Serif+4:opsz,wght@8..60,400..700` with a modern browser user agent, download the woff2 under `/* latin */`, and copy its `unicode-range` into the `@font-face` rule in `_sass/main.scss`.

## Colour scheme

Pages follow the visitor's system light/dark setting through CSS. The header toggle, `assets/js/theme.js`, overrides it: the choice is saved in `localStorage` and applied in `<head>` before the page is drawn, and switching back to the system's scheme clears it. The script is allowed by `script-src 'self'` in the Content Security Policy; without it the toggle is hidden and the system setting applies.

## Menu

On phones the header links move into a menu card that drops in at the top of the screen, opened by the menu button. The menu is a native modal `<dialog>`, so the browser handles focus and closing with Escape; `assets/js/menu.js` opens it and closes it from its close button or the backdrop. Without JavaScript the menu button is hidden and the links stay in the header.

## Projects

`/projects` shows a card for each project in `_data/projects.yml`: its title, a tag (`Game`, `Analysis` or `System`, plain text rather than a link), description and a screenshot. Screenshots are 640 by 360 pixel JPEGs in `assets/img/projects`. A project without one yet has a text-only card, and a card with an `image_dark` shows it instead in dark mode, as Contextual Bandits' and Product Analytics Agent's do. Contextual Bandits' images are the top of the stationary posterior figure, and Product Analytics Agent's are its whole reference architecture diagram, each rendered in each scheme by headless Chrome with the site's stylesheet. The cards are in the data file's order, two to a row, each half the content width, and on phones one to a row, as wide as the screen. A last card on its own is centred. The whole card is the link, and it opens the project in a new tab.

Wand and Wit's card links to its page on this site, `/projects/wand-and-wit` (`_pages/wand-and-wit.md`), until wandandwit.com is up; then point its `url` there. Its screenshots are JPEGs in `assets/img/projects/wand-and-wit`, rendered headless by the game's native client on the biome maps with the ultra preset, at 1920 by 1080. Whole frames are scaled to 1280 by 720; the spell shots are the middle 1280 by 720 of the frame, and each cast animation is an eight-frame strip in two rows of four. The page is Markdown with its galleries as HTML blocks, which kramdown leaves as they are, so an apostrophe or quotation mark in a caption is written as an entity. Its one diagram, `_includes/wand-and-wit/duel-timing.svg`, is written by hand to [docs/figures.md](docs/figures.md) and gives fire bolt's wind-up, release and travel times from the game's `docs/design/SPEC.md`; redraw it if those change.

Contextual Bandits' page, `/projects/contextual-bandits` (`_pages/contextual-bandits.md`), writes up the experiments in the [contextual-bandits](https://github.com/ashbellett/contextual-bandits) repository. Every number on it is from that repository's `docs/results.json`, which `python compare.py` writes. Its charts are the repository's `docs/figures/*.svg`, drawn from the same file by `python -m bandit.figures` and copied unchanged to `_includes/contextual-bandits`, and the page includes each inline in `<figure class="chart">`. They are drawn to [docs/figures.md](docs/figures.md), with no styles or fonts of their own: text takes the page's font, and every colour is one of the site's variables (`--text-color`, `--brand-color`, `--border-color-01` and the series colours), so a chart follows the light/dark setting. `loop.svg`, the diagram of one round, is written by hand in the same way and lives only here. To update the page after a change to the experiments, run both commands there, copy the figures across and bring the page's numbers and tables into line with `docs/results.json`.

Product Analytics Agent has two pages: a short post, `/projects/product-analytics-agent` (`_pages/product-analytics-agent.md`), and technical notes under it, `/projects/product-analytics-agent/technical-notes` (`_pages/product-analytics-agent-technical-notes.md`). Its demo is a replay of a recorded run. Their charts (results, GPU totals and GPU times by workload) are SVG files written in the project's repository by `python -m eval report` to its `report/figures`, and copied unchanged to `_includes/product-analytics-agent`; each sits inline in a `<figure class="chart">` with its numbers in a table beside it. The agent graph, `agent-graph.svg`, and the reference architecture, `reference-architecture.svg`, are drawn by hand and live only there. The reference architecture is in a `<figure class="chart paa">` and is 800 by 450 so that, rendered at 640 by 360, it is also the project's card.

One figure is interactive, the post's trace replay: a React bundle built in that repository with `npm run build:report` and copied to `assets/js/product-analytics-agent/trace.js`, with its data, `trace.json` from the same `python -m eval report`, in `assets/data/product-analytics-agent`. It is a `<div class="paa" data-paa="trace" data-src="..." data-module="...">` holding a short list of the run's steps. `assets/js/lazy-module.js` imports the module named in `data-module` when the reader scrolls to within 200 pixels of the figure, and the bundle replaces the list once its data loads, so the page downloads neither until then, and without JavaScript the list shows. `_sass/product-analytics-agent.scss` keeps room for the replay before it mounts, at heights measured from the replay at its first step, one for each range of screen widths over which its text wraps to the same number of lines, so nothing below it moves; measure them again if a new recording or a change to the replay's text changes its height. The technical notes load no script of its own.

Their styles are in `_sass/product-analytics-agent.scss`. Series colours are the site's three, `--series-color-1` to `--series-color-3` in `_sass/main.scss`: the first slots of a categorical palette checked for colour-vision deficiency on each scheme's background, with values printed on the bars because two of them are below 3:1 contrast in light mode.

A page's screenshots sit in `<div class="shot-gallery">` grids of `<figure>`s, and any of them opens full size over the darkened page when clicked. The page layout adds the viewer, a modal `<dialog>` in `_includes/lightbox.html`, to a page with a gallery. The include also loads `assets/js/lightbox.js`, so only those pages download it, and the script makes each screenshot a button that opens it in the viewer with its caption. A click anywhere or Escape closes it. Without JavaScript the screenshots are plain images.

A project page sets a few sentences apart as a callout, written `{% callout key %}` ... `{% endcallout %}`, where the kind is `key`, `result`, `method` or `limitation`. `_plugins/callout.rb` writes the `<aside>` with the kind's label and its icon from `_includes/icons`, so every page names a kind the same way, and an unknown kind fails the build. The rule down the left and the tint take the kind's colour from the series colours, blue for a key idea, aqua for a result and orange for a limitation, while the label and the text keep the text colour. A method note is outlined, untinted and in smaller text.

A project's page has `project: true` in its front matter, and the page layout does two things for it. It lists the page's sections before the first one, each a link, when there are three or more; `_plugins/contents.rb` builds the list from the page's `<h2>` headings and gives an id to any heading without one, as on a page written in HTML. It also ends the page with a link back to `/projects`. The same front matter sets the page's `image` to the project's card image and its `twitter.card` to `summary_large_image`, so a link to the page shared elsewhere previews with the project's picture. Every other page previews with the profile photo on the small card, as `_config.yml` sets.

## Conventions

Project pages are written to [docs/writing.md](docs/writing.md), and their callouts, diagrams and charts are drawn to [docs/figures.md](docs/figures.md). The `docs` folder is excluded from the built site.

## Search

Notes are searched by topic, note and defined term. A note marks each term it defines in bold, and `_plugins/search.rb` gives every bold term an id from its text, e.g. `/notes/probability/moments#variance`, so a result opens at the definition, which is highlighted. A term defined twice in one note, as `expectation` is in Moments, keeps its first id and the repeat takes the next number, `expectation-2`. Renaming a bold term changes its id, which breaks links to the old one. The plugin publishes the topics, notes and terms as `/notes/search.json`, about 20 KB compressed.

`assets/js/search.js` fetches the index the first time a visitor heads for search, which is why the Content Security Policy allows `connect-src 'self'`. The header's search button, `/` or Ctrl+K (⌘K on a Mac) opens a palette of results, except on `/notes/`, which has a field above the topics that filters them as you type and keeps the query in the address, e.g. `/notes/?q=variance`. Matching ignores case and accents, and Greek letters match their names, so `holder` finds Hölder’s inequality and `sigma` finds σ-algebra. Without JavaScript the button and the field are hidden.

## Term links

The first use in a note of a term that an earlier note defines, in reading order, links to its definition, e.g. *Bayesian model* in Computational Inference links to `/notes/bayesian-statistics/bayesian-inference#bayesian-model`. `_plugins/term-links.rb` adds the links when the site is built. A linked term keeps the text colour with a faint dotted underline, and takes the link colour when hovered.

Terms of two or more words are found automatically, so the notes' markdown needs nothing extra. The plugin matches a bold term's text, ignoring case and allowing a plural in *s* or *es*, outside formulae, headings, bold text and other links, and prefers the longest term, so *standard normal distribution* wins over *normal distribution*. It skips a term in a note that defines it itself, and one that earlier notes define more than once, as *positive definite* is. A bold term with a formula in it or just before it, such as ε-*close*, is never linked.

A single word such as *set*, *sum* or *mean* is often everyday English or another sense, so it is linked only where `_data/term-links.yml` says, at a use that means the defined term: in a labelled sample, 71% of single-word first uses were the defined sense, against 99% for terms of several words. Each note lists its links as

```yaml
bayesian-statistics/computational-inference:
  - {text: function, before: be a, target: "sets/functions#function"}
```

where `text` is the word as written, `before` the words just before it since the last formula or link, `target` the definition as note and id, and an optional `use` picks the second or later of several uses with the same words before them. The build fails if a listed use or target is not found, so after editing a note's text near a listed word, or renaming a bold term, update its entry. The list was made by judging each use of each single word against its definition; a new note's single words are not linked until they are added.

## Links

`_plugins/link-check.rb` fails the build, locally and in CI, if a page links to a page, file or id that the site does not have, and lists each as `page: link`. It reads the written site, so it covers the layouts' links, an inline SVG's references and the data files that scripts fetch, and it finds a path as GitHub Pages serves it: `/notes` from `notes.html` or `notes/index.html`. Links to other sites are not fetched.

## Analytics

Production builds load two analytics services; local builds load neither. [Cloudflare Web Analytics](https://www.cloudflare.com/web-analytics/) counts page views, its site token being `analytics` in `_config.yml`. [PostHog](https://posthog.com/) records page views, clicks, time on page and Core Web Vitals, configured under `posthog` in `_config.yml`. PostHog's library comes from its CDN, always at the latest release, and `assets/js/analytics.js` starts it, because the Content Security Policy blocks PostHog's usual inline snippet. It runs in cookieless mode, so it stores nothing in the browser and needs no consent banner. PostHog's servers tell visitors apart with a daily hash, which requires *Cookieless server hash mode* in the project's settings; without it, PostHog drops every event. Session replay does not work without cookies. The Content Security Policy reads PostHog's hosts from `_config.yml`, so moving to another region needs no other change.

`/privacy` (`_pages/privacy.md`), linked from the footer, tells visitors what the two services collect and what the site stores in the browser. Update it when a service, its settings in `assets/js/analytics.js` or anything a script stores changes.

## Topics

Topics are in dependency order. Topics and sections marked *(planned)* have no notes yet.

### Mathematics

#### 1. Sets
- **Logic**
  - Logical statements
  - Necessity, sufficiency and equivalence
  - Negation, conjunction and disjunction
- **Sets**
  - Membership, equality and subsets
  - Predicates, quantifiers and specification
  - Set operations
- **Functions**
  - Functions, images and composition
  - Injection, surjection and bijection
  - Cardinality, finiteness and countability

#### 2. Linear algebra
- **Vector spaces**
  - Fields and vector spaces
  - Subspaces
  - Linear independence
  - Span, basis and dimension
- **Inner product spaces**
  - Bilinear and sesquilinear forms
  - Positive definiteness
  - Inner products, length and angles
  - Orthogonality and Gram-Schmidt orthonormalisation
- **Linear transformations**
  - Linear transformations
  - Image, kernel and rank
  - Rank-nullity theorem
- **Matrices**
  - Matrix algebra
  - Column space, row space and rank
  - Special matrices
  - Invertibility
- **Determinants**
  - Minors and co-factors
  - Determinants and Laplace expansion
- **Eigenvalues and eigenvectors**
  - Eigenvalues, eigenvectors and the characteristic polynomial
  - Algebraic and geometric multiplicity
  - Diagonalisation
- **Matrix decompositions**
  - Spectral decomposition
  - LU and PLU decompositions
  - Rank factorisation
  - Cholesky decomposition
  - QR decomposition
  - Singular value decomposition and low-rank approximation
  - Moore–Penrose pseudo-inverse
- **Matrix applications** *(planned)*
  - Systems of linear equations
  - Projection

#### 3. Real analysis
- **Real numbers**
  - Absolute value, distance and closeness
  - Bounds, suprema and infima
- **Sequences**
  - Boundedness and monotonicity
  - Convergence and Cauchy sequences
- **Limits**
  - Limits of sequences and limit laws
  - Limits of functions
- **Series**
  - Finite series and series over finite sets
  - Infinite series and convergence tests
  - Power series
  - Sequences of functions and uniform convergence
  - Exponential and trigonometric series and Euler's formula
- **Continuity**
  - Continuity and intervals
  - Intermediate and extreme value theorems
  - Uniform and Lipschitz continuity
  - Monotonic and inverse functions
- **Derivatives**
  - Differentiability and higher-order derivatives
  - Derivative rules
  - Extrema and mean value theorems
  - L'Hôpital's rule and Taylor expansion
  - Multivariate differential calculus
- **Integrals**
  - Partitions and the Riemann integral
  - Fundamental theorems of calculus
  - Integration by parts and substitution
  - Improper integrals
  - Multiple integrals and change of variables
- **Vector calculus**
  - Scalar and vector fields
  - Cross product
  - Gradient, divergence and curl
  - Laplacian and vector identities
  - Line integrals and conservative fields
  - Surface integrals and flux
  - Green's, Stokes' and divergence theorems

#### 4. Topology
- **Metric spaces**
  - Metrics, norms and examples
  - Equivalent metrics and norms
  - Open balls, open and closed sets
  - Interior, closure and boundary
  - Convergence and continuity
- **Completeness**
  - Cauchy sequences and complete spaces
  - Contraction mapping theorem
- **Topological spaces**
  - Topologies and neighbourhoods
  - Bases and the metric topology
  - Subspaces and product topologies
  - Continuity and homeomorphisms
  - Hausdorff spaces
- **Compactness**
  - Open covers and compactness
  - Sequential compactness and the Heine–Borel theorem
  - Continuous functions on compact sets
- **Connectedness**
  - Connected and path-connected sets
  - Continuous images of connected sets
- **Function spaces**
  - Continuous functions and the supremum norm
  - Completeness of continuous functions
  - Weierstrass and Stone–Weierstrass approximation theorems

#### 5. Differential equations
- **Ordinary differential equations**
  - Order, linearity and solutions
  - Initial and boundary value problems
  - Existence and uniqueness
- **First-order equations**
  - Separable equations
  - Linear equations and integrating factors
  - Exact equations
  - Autonomous equations and stability
- **Second-order linear equations**
  - Homogeneous equations with constant coefficients
  - Characteristic equation
  - Superposition and the Wronskian
  - Undetermined coefficients
  - Variation of parameters
- **Systems of equations**
  - Linear systems
  - Matrix exponential
  - Phase portraits
  - Equilibria and linearisation
- **Series and transform methods**
  - Power series solutions
  - Laplace transform
  - Fourier series
- **Partial differential equations**
  - Classification of PDEs
  - Heat equation
  - Wave equation
  - Laplace's equation
  - Separation of variables
- **Boundary value problems**
  - Sturm–Liouville theory
  - Eigenfunction expansions
  - Green's functions

#### 6. Optimisation
- **Convexity**
  - Convex sets and functions
  - Jensen's inequality
  - First- and second-order conditions
  - Operations preserving convexity
  - Implications for minimisation
- **Unconstrained optimisation**
  - Optimisation problems and existence of minimisers
  - Optimality conditions
  - Line search methods and convergence rates
  - Gradient descent
  - Newton and quasi-Newton methods
- **Constrained optimisation**
  - Constraints and active sets
  - Substitution method
  - Lagrangian multipliers
  - Karush-Kuhn-Tucker conditions
  - Lagrangian duality
  - Linear programming and the simplex method
  - Interior point methods

#### 7. Probability
- **Events**
  - Experiments, outcomes and events
  - Algebras and sigma algebras
- **Probability spaces**
  - Probability measures and axioms
  - Marginal and joint probability
  - Independent events
- **Conditional probability**
  - Conditional probability and independence
  - Total probability and Bayes' theorem
- **Random variables**
  - Pushforward probability measure and support
  - Discrete and continuous random variables
  - Random vectors, joint, marginal and conditional distributions
  - Transformations of random variables
- **Moments**
  - Expectation
  - Variance and higher-order moments
  - Covariance and correlation
  - Conditional expectation and variance
  - Probability, moment and characteristic generating functions
- **Distributions**
  - Parametric families and quantiles
  - Discrete uniform, Bernoulli, binomial, geometric and Poisson
  - Continuous uniform, exponential, gamma, beta and chi-squared
  - Normal, Student's t and F
  - Multinomial, multivariate normal and Dirichlet
  - Exponential families
- **Concentration bounds**
  - Markov, Chebyshev and Chernoff bounds
  - Jensen, Cauchy-Schwarz, Hölder and Lyapunov inequalities
  - Sub-Gaussian variables, Hoeffding and Bernstein inequalities
  - McDiarmid, Efron-Stein and Gaussian concentration
- **Probabilistic convergence**
  - Pointwise and uniform convergence
  - Almost sure convergence, convergence in probability and in mean
  - Convergence in distribution
  - Continuous mapping and Slutsky's theorems
  - Delta method
- **Limit theorems**
  - Laws of large numbers and the Glivenko-Cantelli theorem
  - Central limit theorems
  - Order statistics
- **Stochastic processes**
  - Processes, sample paths and finite-dimensional distributions
  - Mean, autocovariance and stationarity
  - Gaussian processes
  - Wiener process and martingales
  - Poisson and renewal processes
  - Markov chains

#### 8. Frequentist statistics
- **Samples**
  - Random samples and populations
  - Statistics and sampling distributions
  - Summary statistics
- **Sufficiency**
  - Sufficient statistics
  - Factorisation theorem
- **Estimators**
  - Bias, standard error and mean squared error
  - Consistency and asymptotic normality
  - Score, Fisher information and the Cramér-Rao lower bound
  - Efficiency
- **Point estimation**
  - Method of moments
  - Likelihood function
  - Maximum likelihood estimation and its asymptotics
- **Interval estimation**
  - Interval estimators
  - Coverage probability
  - Confidence intervals
- **Hypothesis testing**
  - Null and alternative hypotheses
  - Test statistics, critical regions and p-values
  - Type I and II errors and power
  - Neyman-Pearson lemma and uniformly most powerful tests
  - Likelihood ratio, Wald and score tests
  - Standard parametric and non-parametric tests
  - Multiple testing

#### 9. Bayesian statistics
- **Bayesian inference**
  - Prior, likelihood, posterior and marginal likelihood
  - Sequential updating and nuisance parameters
  - Posterior predictive distribution
  - Exchangeability and de Finetti's representation theorem
- **Priors**
  - Conjugate priors and exponential families
  - Improper, flat, Jeffreys and reference priors
  - Weakly informative priors
  - Hierarchical priors and shrinkage
  - Posterior consistency and the Bernstein-von Mises theorem
- **Posterior summaries**
  - Loss, utility and Bayes actions
  - Posterior mean, median and mode
  - Credible intervals and highest posterior density regions
  - Posterior probabilities of hypotheses
  - Prediction
- **Computational inference**
  - Intractable integrals
  - Monte Carlo, rejection and importance sampling
  - Markov chain Monte Carlo
  - Metropolis-Hastings, Gibbs and Hamiltonian Monte Carlo
  - Laplace approximation and variational inference
- **Model choice**
  - Model uncertainty and Bayes factors
  - Bayesian model averaging
  - Model selection and information criteria
  - Posterior predictive checking

#### 10. Causal inference
- **Potential outcomes**
  - Units, treatments and potential outcomes
  - Individual and average causal effects
  - Fundamental problem of causal inference
  - Stable unit treatment value assumption
  - Causal estimands
  - Association, selection bias and confounding
- **Causal graphs**
  - Directed acyclic graphs, paths and colliders
  - Structural causal models
  - Markov factorisation and d-separation
  - Interventions and the do-operator
  - Counterfactuals
  - Confounders, mediators, colliders and selection
- **Identification**
  - Randomised experiments
  - Ignorability, positivity and consistency
  - Adjustment formula and the backdoor criterion
  - Front-door criterion
  - Do-calculus
  - Bounds and partial identification
- **Estimation under ignorability**
  - Outcome regression
  - Propensity scores and balancing
  - Stratification and matching
  - Inverse probability weighting
  - Doubly robust estimation
  - Influence functions, efficiency and double machine learning
- **Instrumental variables**
  - Instrument assumptions
  - Wald estimator and two-stage least squares
  - Compliance types and the local average treatment effect
  - Weak instruments and overidentification
- **Quasi-experimental designs**
  - Fixed effects and panel data
  - Difference-in-differences and parallel trends
  - Event studies and staggered adoption
  - Regression discontinuity designs
  - Synthetic control
- **Mediation and time-varying treatments**
  - Direct and indirect effects
  - Sequential ignorability and the mediation formula
  - Time-varying confounding
  - G-formula
  - Marginal structural models and inverse probability of treatment weighting
  - Structural nested models and g-estimation
- **Heterogeneous effects and sensitivity**
  - Conditional average treatment effects and effect modification
  - Meta-learners, the R-learner and causal forests
  - Policy learning
  - Unmeasured confounding and sensitivity models
  - Cornfield conditions and E-values
- **Causal discovery**
  - Markov equivalence
  - Faithfulness and causal sufficiency
  - Constraint-based algorithms
  - Score-based algorithms
  - Functional causal models
  - Latent variables and interventional data

### Machine learning *(planned)*

#### 11. Supervised learning
- **Linear models**
  - Linear regression
  - Logistic regression
  - Multinomial regression
  - Generalised linear models
- **Non-linear models**
  - Polynomial regression
  - Spline regression
  - Fourier and wavelet bases
  - Generalised additive models
- **Kernel models**
  - Maximal margin classifier
  - Support vector classifier
  - Support vector machines
- **Tree models and ensembling**
  - Classification and regression trees
  - Bagging
  - Random forests
  - Boosting
  - Voting and stacked ensembles
- **Resampling methods**
  - Cross-validation
  - Bootstrap methods
- **Feature selection**
  - Exhaustive search
  - Subset selection
  - Recursive feature elimination
  - Regularisation penalties
- **Model selection**
  - Adjusted R-squared
  - Mallows's Cp
  - AIC and BIC
  - Loss functions
  - Validation metrics

#### 12. Unsupervised learning
- **Dimension reduction**
  - Principal components analysis
  - Canonical correlation analysis
  - Factor analysis
  - Independent components analysis
- **Manifold learning**
  - Multi-dimensional scaling
  - Isometric feature mapping
  - Local linear embeddings
  - Stochastic neighbourhood embeddings and t-SNE
  - Spectral embeddings
- **Density estimation**
  - Gaussian mixture models
  - Expectation-maximisation algorithm
  - Histogram estimators
  - Kernel density estimators
- **Clustering**
  - K-means clustering
  - K-medoids and PAM
  - Affinity propagation
  - Spectral clustering
  - Agglomerative hierarchical clustering
  - DBSCAN
  - Biclustering
  - Cluster evaluation
- **Novelty and outlier detection**
  - One-class support vector machine
  - Elliptic envelope
  - Isolation forest
  - Local outlier factor
- **Association rule learning**
  - Apriori algorithm
  - ECLAT algorithm
  - FP-growth algorithm
- **Covariance estimation**
  - Empirical covariance
  - Shrinkage methods
  - Minimum covariance determinant

#### 13. Bayesian models
- **Linear models**
  - Conjugate prior
  - Reference prior
  - General basis functions
  - Generalised linear models
- **Non-parametric models**
  - Random probability measures
  - Dirichlet processes
  - Pólya Trees
  - Partition models
  - Gaussian processes
  - Spline models
  - Partition regression models
- **Mixture models**
  - Finite mixture models
  - Dirichlet process mixture models
  - Mixed-membership models
  - Latent factor models
- **Graphical models**
  - Belief networks
  - Markov networks
  - Factor graphs

#### 14. Deep learning
- **Activation functions**
  - Linear
  - Sigmoid
  - RELU
  - ELU
  - Softmax
- **Loss functions**
  - Mean squared error
  - Cross-entropy loss
  - Cosine similarity
  - KL divergence
- **Optimisers**
  - Stochastic gradient descent
  - Momentum
  - Nesterov momentum
  - Adagrad
  - RMSprop
  - Adam
- **Initialisers**
  - Glorot/Xavier initialisation
  - Orthogonal initialisation
- **Regularisation**
  - Weight sharing
  - Dropout
  - Weight regularisation
  - Early stopping/patience
- **Normalisation**
  - Batch normalisation
  - Layer normalisation
- **Feed-forward networks**
  - Neuron unit
  - Multi-layer perceptron
- **Convolutional networks**
  - Convolution operation
  - Pooling
  - Padding and stride
  - Transposed convolutions
- **Recurrent networks**
  - RNN cell
  - Stacked and bi-directional RNNs
  - Back-propagation through time
  - Long short term memory cell
- **Transformer networks**
  - Multi-head attention
  - Positional encoding
  - Transformer architecture
- **Normalising flows**
  - Bijectors
  - Autoregressive flows
  - Masked autoregressive flow (MAF)
  - Masked autoencoder for distribution estimation (MADE)
  - Inverse autoregressive flow (IAF)
  - Non-linear independent components estimation (NICE)
  - RealNVP model
  - Glow model
- **Auto-encoder networks**
  - Bottleneck architecture
  - Evidence lower bound (ELBO)
  - Reparameterisation trick
  - Variational auto-encoder
- **Bayesian networks**
  - Aleatoric and epistemic uncertainty
  - Bayes by backpropagation
  - MC dropout
  - Uncertainty estimation

#### 15. Agent systems
- **Multi-armed bandits**
  - Optimal arm identification
  - Regret minimisation
  - Optimistic approaches
  - Thompson sampling
  - Contextual bandits
  - Bayesian optimisation
- **Reinforcement learning**
  - Markov decision processes
  - Dynamic programming
  - Q-learning
  - Importance sampling
  - Linear function approximation
  - Deep Q-learning
  - Policy gradient methods

#### 16. Structured data analysis
- Data types
- Data summaries
- Data transformations
- Data quality
- Data visualisation
- Temporal data
- Spatial data
- Multivariate data

#### 17. Unstructured data analysis
- **Networks**
  - Vertices and edges
  - Adjacency and direction
  - Neighbourhoods
  - Paths and cycles
  - Cliques and separation
  - Graph data structures
  - Graph embeddings
  - Search algorithms
  - Pathfinding algorithms
  - Minimum weight spanning tree
  - Community detection
  - Graph classification
- **Images**
  - Image histograms
  - Affine transformations
  - Denoising
  - Edge detection
  - Feature detection
  - Image segmentation
  - Pose estimation
  - Motion estimation
  - Stereo correspondence
  - Object recognition
- **Language**
  - Word classification
  - Word embeddings
  - Text clustering
  - Sequence modelling

#### 18. Big data methods
- **Optimisation**
  - Gradient descent methods
  - Distributed, stochastic gradient descent
  - Stochastic variational inference
- **Markov chain Monte Carlo**
  - Divide and conquer methods
  - Subsampling methods
- **Streaming**
  - Parameter estimation
  - Forgetting factors
  - Change point detection
