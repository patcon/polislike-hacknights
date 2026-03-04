.PHONY: render regen

# Render every hacknight-orientation.md found in this tree to a PDF beside it.
render:
	@find . -name 'hacknight-orientation.md' | while read f; do \
		out="$${f%.md}.pdf"; \
		echo "  marp $$f -> $$out"; \
		marp "$$f" -o "$$out"; \
	done

# Regenerate a single deck from its PROMPT.md using Claude Code.
# Usage: make regen DECK=hacknight-orientation.md
#        make regen DECK=valency-anndata/hacknight-orientation.md
DECK ?= hacknight-orientation.md
regen:
	@dir=$$(dirname "$(DECK)"); \
	prompt="$$dir/PROMPT.md"; \
	if [ ! -f "$$prompt" ]; then echo "Error: $$prompt not found" && exit 1; fi; \
	echo "Regenerating $(DECK) from $$prompt ..."; \
	claude -p "$$(cat $$prompt)" > "$(DECK)"
