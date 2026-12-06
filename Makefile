# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html
# Suffix rules: https://www.gnu.org/software/make/manual/html_node/Suffix-Rules.html

# Sort target rules and variable definitions alphabetically where order has no effect.
# Write prerequisite lists with one prerequisite per line.

include share/init-repo/Makefile

.SUFFIXES:

check: \
	check-document-references \
	check-local-links \
	check-shell \
	test

.PHONY: check-document-references
check-document-references:
	./tests/check-document-references.sh

.PHONY: check-local-links
check-local-links:
	lychee --include-fragments=anchor-only --no-progress --offline \
		'*.md' \
		'share/init-repo/**/*.md' \
		'specifications/**/*.md'

.PHONY: check-shell
check-shell:
	shellcheck \
		.githooks/* \
		bin/init-repo \
		install.sh \
		tests/*.sh

.PHONY: test
test:
	./tests/commit-messages.sh
	./tests/document-references.sh
	./tests/initialize-checkout.sh
	./tests/initialize.sh
	./tests/install-interruption.sh
	./tests/merge-hooks.sh
