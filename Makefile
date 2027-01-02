.PHONY: setup
setup:
	mise install
	prek install

.PHONY: test
test:
	TARGET_OS=$${TARGET_OS:-macos} bash ./scripts/run_unit_test.sh

.PHONY: format
format:
	shfmt --indent 4 --space-redirects --diff .

.PHONY: lint
lint:
	find install scripts -type f -name '*.sh' -print0 | xargs -0 shellcheck -x
