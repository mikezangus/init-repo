# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html
# Suffix rules: https://www.gnu.org/software/make/manual/html_node/Suffix-Rules.html
# Wildcard function: https://www.gnu.org/software/make/manual/html_node/Wildcard-Function.html

# Sort target rules and variable definitions alphabetically where order has no effect.
# Write prerequisite lists with one prerequisite per line.

.DEFAULT_GOAL := check

.PHONY: check
check:
	git diff --cached --check
	git diff --check

.SUFFIXES:

SHELLCHECK ?= shellcheck

check: \
	check-local-links \
	check-shell \
	test

.PHONY: check-document-references
check-document-references:
	./tests/check-document-references.sh

.PHONY: check-local-links
check-local-links:
	lychee --include-fragments=anchor-only --no-progress --offline '**/*.md'

.PHONY: check-shell
check-shell:
	./tests/support/check-shell-files.sh $(SHELLCHECK)

.PHONY: test
test:
	@./tests/support/check-shell-files.sh --tests sh -ec 'for suite do "$$suite"; done' sh
