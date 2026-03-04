# hacknights

Slide decks for hacknight orientations, one subdirectory per project.

Each deck is a Marp markdown file (`hacknight-orientation.md`) that renders to
PDF or HTML. The prompt used to generate the deck is stored alongside it in
`PROMPT.md` for reproducibility.

> **Note:** Project subdirectories (e.g. `valency-anndata/`) will be added as
> git submodules. For now the decks live directly in this directory.

---

## Install

```sh
npm install -g @marp-team/marp-cli
```

Verify:

```sh
marp --version
```

---

## Usage

```sh
# Render all decks to PDF
make render

# Regenerate a deck from its prompt using Claude Code
make regen DECK=hacknight-orientation.md
```

---

## How decks are generated

Each deck is produced by running the prompt in `PROMPT.md` through Claude Code
(the `claude` CLI). The `make regen` target automates this:

```sh
claude -p "$(cat PROMPT.md)" > hacknight-orientation.md
```

The prompt instructs Claude to output only the raw Marp markdown (no prose
wrapping). After regeneration, review the diff and re-render with `make render`.
