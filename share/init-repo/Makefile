# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html

# Alphabetize independent entries. List multiple prerequisites one per line.

.DEFAULT_GOAL := check

.PHONY: check

check:
	git diff --cached --check
	git diff --check
