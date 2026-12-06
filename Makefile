# Default goal: https://www.gnu.org/software/make/manual/html_node/Special-Variables.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html
# Rule syntax: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html

# Sort target rules and variable definitions alphabetically where order has no effect.
# Write prerequisite lists with one prerequisite per line.

.DEFAULT_GOAL := check

.PHONY: check
check:
	git diff --cached --check
	git diff --check

# Suffix rules: https://www.gnu.org/software/make/manual/html_node/Suffix-Rules.html
.SUFFIXES:

# Wildcards: https://www.gnu.org/software/make/manual/html_node/Wildcard-Function.html
TEST_SUITES := $(wildcard tests/*.sh)

check: \
	check-local-links \
	check-shell \
	test

.PHONY: check-document-references
check-document-references: tests/check-document-references.sh

.PHONY: check-local-links
check-local-links:
	lychee --include-fragments=anchor-only --no-progress --offline '**/*.md'

.PHONY: check-shell
check-shell:
	shellcheck \
		.githooks/* \
		checkout/refresh-starter-prefixes \
		install.sh \
		libexec/init-repo \
		tests/*.sh \
		tests/support/*.sh

.PHONY: test
test: $(TEST_SUITES)

.PHONY: $(TEST_SUITES)
$(TEST_SUITES):
	./$@
