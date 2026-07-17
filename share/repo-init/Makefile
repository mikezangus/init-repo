# This file names and runs repository-owned commands.
# Add a command here only when the command changes repository-owned state or
# verifies repository-owned state and no single-purpose command file owns that
# action.
# This file's .PHONY list is the command list.
# A command name, its help line, and `make <command>` must denote the same
# action.
# Commands are ordered alphabetically.

.DEFAULT_GOAL := help

.PHONY: \
	check \
	clean \
	commit-check \
	format \
	generate \
	help \
	install \
	lint \
	push-check \
	test \
	typecheck

check:
	@printf '%s\n' 'check: repository verification command is undefined' >&2
	@exit 1

clean:
	@printf '%s\n' 'clean: no repository-owned generated files are defined'

commit-check:
	@printf '%s\n' 'commit-check: commit verification command is undefined' >&2
	@exit 1

format:
	@printf '%s\n' 'format: repository formatting command is undefined' >&2
	@exit 1

generate:
	@printf '%s\n' 'generate: derived-file generation command is undefined' >&2
	@exit 1

help:
	@printf '%s\n' \
		'Commands:' \
		'  make check         Run the repository verification command.' \
		'  make clean         Remove repository-owned generated files.' \
		'  make commit-check  Run the commit verification command.' \
		'  make format        Run the repository formatting command.' \
		'  make generate      Run the derived-file generation command.' \
		'  make install       Run the repository install command.' \
		'  make lint          Run the repository lint command.' \
		'  make push-check    Run the primary-branch push verification command.' \
		'  make test          Run the repository test command.' \
		'  make typecheck     Run the repository typecheck command.'

install:
	@printf '%s\n' 'install: repository install command is undefined' >&2
	@exit 1

lint:
	@printf '%s\n' 'lint: repository lint command is undefined' >&2
	@exit 1

push-check:
	@printf '%s\n' 'push-check: primary-branch push verification command is undefined' >&2
	@exit 1

test:
	@printf '%s\n' 'test: repository test command is undefined' >&2
	@exit 1

typecheck:
	@printf '%s\n' 'typecheck: repository typecheck command is undefined' >&2
	@exit 1
