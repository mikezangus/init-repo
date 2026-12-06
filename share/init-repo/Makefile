# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html

# Sort target rules and variable definitions alphabetically where order has no effect.
# Write prerequisite lists with one prerequisite per line.

.DEFAULT_GOAL := check

.PHONY: \
	check \
	check-document-references

check:
	git diff --cached --check
	git diff --check

check-document-references:
	./tests/check-document-references.sh
