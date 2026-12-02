$(VERBOSE).SILENT:
.DEFAULT_GOAL := help

ifndef ADMIT
ADMIT := $(shell command -v admit >/dev/null 2>&1 && echo admit)
endif
export ADMIT

.PHONY: help
help: # Prints out help
	@IFS=$$'\n' ; \
	help_lines=(`fgrep -h "##" $(MAKEFILE_LIST) | fgrep -v fgrep | sed -e 's/\\$$//' | sed -e 's/##/:/'`); \
	printf "%-30s %s\n" "target" "help" ; \
	printf "%-30s %s\n" "------" "----" ; \
	for help_line in $${help_lines[@]}; do \
			IFS=$$':' ; \
			help_split=($$help_line) ; \
			help_command=`echo $${help_split[0]} | sed -e 's/^ *//' -e 's/ *$$//'` ; \
			help_info=`echo $${help_split[2]} | sed -e 's/^ *//' -e 's/ *$$//'` ; \
			printf '\033[36m'; \
			printf "%-30s %s" $$help_command ; \
			printf '\033[0m'; \
			printf "%s\n" $$help_info; \
	done
	@echo

.PHONY: lint
lint: ## lints the codebase
	cargo fmt
	$(ADMIT) cargo clippy --workspace --all-targets --all-features -- -D warnings
	deno lint ./src-ts/**/*.ts
	deno doc --lint ./src-ts/**/*.ts
	deno fmt ./src-ts/**/*.ts

.PHONY: test
test: ## runs tests
	cargo fmt --check
	$(ADMIT) cargo check
	$(ADMIT) cargo clippy --workspace --all-targets --all-features -- -D warnings
	$(ADMIT) cargo test
	deno test --allow-read

.PHONY: fix
fix: ## auto-fixes (some) linter issues
	$(ADMIT) cargo fix --allow-dirty --allow-staged
	$(ADMIT) cargo clippy --workspace --all-targets --all-features --fix --allow-dirty --allow-staged

.PHONY: publish_dry_run
publish_dry_run: ## dry run of publishing libraries to crates.io and JSR
	echo "\033[1;35m[Packaging Rust]\033[0m"
	$(ADMIT) cargo publish --package byte-transcoder --dry-run --allow-dirty
	cargo package --package byte-transcoder --list --allow-dirty
	echo "\033[1;35m[Packaging Typescript]\033[0m"
	deno publish --dry-run --allow-dirty
	echo "\033[1;35m[Finished Dry-Run Publish]\033[0m"
