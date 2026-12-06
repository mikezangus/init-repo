# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html
# Suffix rules: https://www.gnu.org/software/make/manual/html_node/Suffix-Rules.html

# Sort target rules and variable definitions alphabetically where order has no effect.
# Write prerequisite lists with one prerequisite per line.

.DEFAULT_GOAL := check

.PHONY: \
	check \
	check-document-references \
	check-local-links \
	check-shell \
	test

.SUFFIXES:

check: \
	check-document-references \
	check-local-links \
	check-shell \
	test

check-document-references:
	./share/init-repo/tests/check-document-references.sh

check-local-links:
	lychee --include-fragments=anchor-only --no-progress --offline \
		'*.md' \
		'share/init-repo/**/*.md'

check-shell:
	shellcheck \
		bin/init-repo \
		install.sh \
		share/init-repo/.githooks/* \
		share/init-repo/tests/*.sh \
		tests/*.sh

test:
	./tests/commit-messages.sh
	./tests/document-references.sh
	./tests/initialize.sh
	./tests/install-interruption.sh
	./tests/merge-hooks.sh
