# Targets, prerequisites, and recipes: https://www.gnu.org/software/make/manual/html_node/Rule-Syntax.html
# Standard targets: https://www.gnu.org/software/make/manual/html_node/Standard-Targets.html
# Phony targets: https://www.gnu.org/software/make/manual/html_node/Phony-Targets.html

.PHONY: check install

check:
	./tests/initialize.sh
	./tests/commit-messages.sh

install:
	./install.sh
