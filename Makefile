.PHONY: render regen

# Render hacknight-orientation.md to a PDF in outputs/.
render:
	marp hacknight-orientation.md -o outputs/hacknight-orientation.pdf

# Regenerate hacknight-orientation.md from PROMPT.md using Claude Code,
# drawing context from repos/valency-anndata/.
regen:
	claude -p "$$(cat PROMPT.md)" > hacknight-orientation.md
