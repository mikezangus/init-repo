.PHONY: check install

check:
	./tests/initialize.sh
	./tests/commit-messages.sh

install:
	./install.sh
