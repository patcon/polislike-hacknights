---
marp: true
theme: default
paginate: true
style: |
  :root {
    --navy:   #1A3A5C;
    --blue:   #2E77B8;
    --orange: #E8703A;
    --cream:  #F5F7FA;
    --gray:   #64748B;
    --charcoal: #2D3748;
  }

  section {
    background: var(--cream);
    color: var(--charcoal);
    font-family: "Trebuchet MS", sans-serif;
    padding: 48px 64px;
  }

  section.title {
    background: var(--navy);
    color: white;
    justify-content: flex-end;
  }

  section.dark {
    background: var(--navy);
    color: white;
  }

  h1 { color: var(--navy); font-size: 2em; margin-bottom: 0.2em; }
  h2 { color: var(--orange); font-size: 1.3em; font-weight: normal; margin-top: 0; }

  section.title h1 { color: var(--orange); font-size: 2.4em; }
  section.title h2 { color: #D6E8F5; font-size: 1.1em; }
  section.dark  h1 { color: white; }
  section.dark  h2 { color: var(--orange); }

  ul { margin-top: 0.5em; }
  li { margin-bottom: 0.4em; font-size: 0.95em; }

  code {
    background: #1E293B;
    color: #94A3B8;
    border-radius: 4px;
    padding: 0 4px;
  }

  pre {
    background: #1E293B;
    border-radius: 8px;
    padding: 1em 1.2em;
  }
  pre code { color: #94A3B8; background: none; padding: 0; }

  .cols { display: grid; grid-template-columns: 1fr 1fr; gap: 2em; }
  .card {
    background: white;
    border-left: 4px solid var(--orange);
    border-radius: 4px;
    padding: 0.8em 1em;
    margin-bottom: 0.7em;
    box-shadow: 0 1px 4px rgba(0,0,0,0.08);
  }
  .card strong { color: var(--navy); display: block; margin-bottom: 0.2em; }

  footer { color: var(--gray); font-size: 0.7em; }
  section.title footer { color: #D6E8F5; }
  section.dark  footer { color: #D6E8F5; }
---

<!-- _class: title -->
<!-- _footer: "Civic Tech Toronto · March 2026" -->

# Making Sense of Public Opinion at Scale

## A hacknight orientation to `valency-anndata`

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# The Challenge

When thousands of people share opinions, what do they actually think?

Traditional approaches fall short:

- **Simple averages** mask disagreement — "the average person" may not exist
- **Majority votes** erase minority perspectives
- **Manual review** doesn't scale to thousands of responses
- **Not everyone answers every question** — data is inherently sparse

> We need a way to find structure in a big, incomplete opinion matrix.

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# What is Polis?

An open-source platform for real-time, large-scale opinion gathering.

- Participants read statements and vote **agree / disagree / pass**
- Anyone can submit new statements for others to react to
- Scales from dozens to hundreds of thousands of participants
- Used by Taiwan's vTaiwan civic consultations, climate deliberation projects, and governments worldwide

The output is a **participants × statements vote matrix** — the raw material for analysis.

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# The Data Model

Every Polis conversation produces a sparse vote matrix:

|           | stmt 1 | stmt 2 | stmt 3 | stmt 4 |
|-----------|--------|--------|--------|--------|
| person A  | +1     | –1     |        | +1     |
| person B  |        | +1     | –1     |        |
| person C  | +1     |        | +1     | –1     |

- **+1** agree · **–1** disagree · *(blank)* not yet seen
- Rows = participants (observations)
- Columns = statements (variables / features)
- Lots of missing values — most people don't see every statement

---

<!-- _class: dark -->
<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# An Unlikely Inspiration

## Single-cell biology solved the same problem first

<div class="cols">
<div>

**Cells × Genes matrix**
- Gene expression level per cell
- Sparse, high-dimensional
- Goal: find cell types

</div>
<div>

**Participants × Statements matrix**
- Vote reaction per person
- Sparse, high-dimensional
- Goal: find opinion groups

</div>
</div>

The algorithms — imputation, dimensionality reduction, clustering — transfer directly. We borrow the whole toolchain.

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# The Analysis Pipeline

Three steps turn a raw vote matrix into an opinion map:

<div class="card">
<strong>① Impute — fill the blanks</strong>
Best-guess values for unseen statements (mean, KNN, …). Required before the next step.
</div>

<div class="card">
<strong>② Reduce dimensions — make a map</strong>
Project thousands of participants into 2D (PCA, PaCMAP). People with similar opinions land near each other.
</div>

<div class="card">
<strong>③ Cluster — label the groups</strong>
K-means assigns each participant to an opinion group. Lets you compute per-group statistics on statements.
</div>

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# `valency-anndata` — the Python Toolkit

A library for running and exploring Polis-style pipelines in Jupyter notebooks.
Inspired by **scanpy** and the **scverse** single-cell biology ecosystem.

```python
import valency_anndata as val

# Load any Polis conversation by URL
adata = val.datasets.polis.load("https://pol.is/report/r29kkytnipymd3exbynkd")

# Run the full reference pipeline
val.tools.recipe_polis(adata)

# Visualize the opinion map, coloured by cluster
val.viz.embedding(adata, basis="pca_polis", color="kmeans_polis")
```

- `val.datasets` — load data · `val.pp` — impute, QC · `val.tl` — pipeline, clustering
- `val.viz` — opinion maps, schematic diagrams
- sklearn-compatible: swap in your own algorithms

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# What You Can Explore

- **Opinion maps** — who clusters together, where the divides are, how polarized a conversation is

- **Consensus statements** — what does _everyone_ agree on, despite their differences?

- **Pipeline comparison** — change the imputer or reducer; see how the map shifts

- **Group statistics** — for each cluster, what are the defining statements?

- **Schematic diagrams** — visual before/after diffs of what each pipeline step does to the data

```python
# Wrap any pipeline block to get a before/after visual diff
with val.viz.schematic_diagram(diff_from=adata):
    val.tools.recipe_polis(adata, key_added_pca="X_pca_polis")
```

---

<!-- _footer: "valency-anndata · github.com/patcon/valency-anndata" -->

# How to Get Involved

No prior Polis or bioinformatics experience needed.

<div class="cols">
<div>

**🐍 Python / data science**
Add imputers, reducers, or clustering algorithms. Write tests. Improve the API.

**📓 Jupyter notebooks**
Build tutorial notebooks. Explore new Polis datasets. Improve the example notebook.

</div>
<div>

**🎨 Design / UX**
Improve the schematic diagram SVG. Better embedding visualizations.

**✍️ Writing / research**
Improve docs. Explain algorithms accessibly. Find interesting public Polis conversations.

</div>
</div>

---

<!-- _class: dark -->
<!-- _footer: "Civic Tech Toronto · March 2026" -->

# Let's map opinion together.

**Tonight:** explore a Polis dataset, try running the pipeline, or help improve the docs.

&nbsp;

- 📦 `pip install valency-anndata`
- 🐙 github.com/patcon/valency-anndata
- 💬 Ask in the Civic Tech Toronto Slack
