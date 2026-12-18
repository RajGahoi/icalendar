### Defensive settings for make:
# https://tech.davis-hansson.com/p/make/
# https://www.gnu.org/software/bash/manual/html_node/The-Set-Builtin.html
# https://www.man7.org/linux/man-pages/man1/bash.1.html
SHELL:=bash
.ONESHELL:
.SHELLFLAGS:=-eu -o pipefail -O inherit_errexit -c
.DELETE_ON_ERROR:
.DEFAULT_GOAL   = help
MAKEFLAGS		+= --warn-undefined-variables
MAKEFLAGS		+= --no-builtin-rules

# Set maximum supported Python version.
PYTHON_VERSION_MAX = "3.15"

# You can set these variables from the command line.
PYTHON_VERSION  ?= $(PYTHON_VERSION_MAX)
SPHINXOPTS      ?=
VALEOPTS        ?=
# icalendar version
VERSION			?=
ZIZMOROPTS      ?=

# Internal variables.
RUFFPATH        = "$(realpath .venv/bin/ruff)"
SPHINXAUTOBUILD = "$(realpath .venv/bin/sphinx-autobuild)"
SPHINXBUILD     = "$(realpath .venv/bin/sphinx-build)"
TOWNCRIERPATH   = "$(realpath .venv/bin/towncrier)"
DOCS_DIR        = ./docs/
BUILDDIR        = ../_build
ALLSPHINXOPTS   = -W -d $(BUILDDIR)/doctrees $(SPHINXOPTS) .
VALEFILES       := $(shell find $(DOCS_DIR) -type f -name "*.rst" -print)  # Also add `src` for docstrings.

# Add the following 'help' target to your Makefile
# And add help text after each target name starting with '\#\#'
.PHONY: help
help:  # This help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'


# environment management
.venv:  ## Install required Python, create Python virtual environment, and install package requirements
	@uv python install "$(PYTHON_VERSION)"
	@uv venv --python "$(PYTHON_VERSION)"
	@uv sync --group dev
	@uv run prek install

.PHONY: sync
sync:  ## Sync package requirements
	@uv sync

.PHONY: init
init: clean clean-python .venv  ## Clean docs build directory, Python virtual environment, and initialize Python virtual environment

.PHONY: clean
clean:  ## Clean docs build directory
	cd $(DOCS_DIR) && rm -rf $(BUILDDIR)/

.PHONY: clean-python
clean-python: clean  ## Clean Python virtual environment
	rm -rf .venv/ uv.lock
# /environment management


# documentation builders
.PHONY: html
html: .venv  ## Build HTML pages
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b html $(ALLSPHINXOPTS) $(BUILDDIR)/html
	@echo
	@echo "Build finished. The HTML pages are in $(BUILDDIR)/html."

.PHONY: livehtml
livehtml: .venv  ## Rebuild Sphinx documentation on changes, with live-reload in the browser
	cd "$(DOCS_DIR)" && ${SPHINXAUTOBUILD} \
		--watch "../src/icalendar/" \
		--watch "../CHANGES.rst" \
		--re-ignore ".*\\.swp|.*\\.typed" \
		--ignore "../src/icalendar/tests" \
		--ignore "../src/icalendar/fuzzing" \
		--port 8050 \
		-b html . "$(BUILDDIR)/html" $(SPHINXOPTS) $(O)

.PHONY: dirhtml
dirhtml: .venv  ## Build HTML pages where the directory name becomes the root of the file name with an index.html inside
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b dirhtml $(ALLSPHINXOPTS) $(BUILDDIR)/dirhtml
	@echo
	@echo "Build finished. The HTML pages are in $(BUILDDIR)/dirhtml."

.PHONY: singlehtml
singlehtml: .venv  ## Build a single HTML page
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b singlehtml $(ALLSPHINXOPTS) $(BUILDDIR)/singlehtml
	@echo
	@echo "Build finished. The HTML page is in $(BUILDDIR)/singlehtml."

.PHONY: text
text: .venv  ## Build text files
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b text $(ALLSPHINXOPTS) $(BUILDDIR)/text
	@echo
	@echo "Build finished. The text files are in $(BUILDDIR)/text."

.PHONY: sphinx-changes
sphinx-changes: .venv  ## Build changes to documentation
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b changes $(ALLSPHINXOPTS) $(BUILDDIR)/changes
	@echo
	@echo "The overview file is in $(BUILDDIR)/changes."
# /documentation builders


# test
.PHONY: linkcheck
linkcheck: .venv  ## Run linkcheck
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b linkcheck $(ALLSPHINXOPTS) $(BUILDDIR)/linkcheck
	@echo
	@echo "Link check complete; look for any errors in the above output " \
		"or in $(BUILDDIR)/linkcheck/ ."

.PHONY: linkcheckbroken
linkcheckbroken: .venv  ## Run linkcheck and show only broken links
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b linkcheck $(ALLSPHINXOPTS) $(BUILDDIR)/linkcheck | GREP_COLORS='0;31' grep -wi "[^.]broken\|redirect" --color=always && if test $$? = 0; then exit 1; fi || test $$? = 1
	@echo
	@echo "Link check complete; look for any errors in the above output " \
		"or in $(BUILDDIR)/linkcheck/ ."

.PHONY: vale
vale: .venv  ## Run Vale style, grammar, and spell checks
	@uv run vale sync
	@uv run vale --no-wrap $(VALEOPTS) $(VALEFILES); \
	if [ $$? = 0 ]; then \
		echo; \
		echo "Vale passed!"; \
	else \
		echo; \
		echo "Vale spell, style, and grammar check failed."; \
		echo "Read the error messages above to see what didn't pass."; \
		echo "For guidance of how to correct the errors, see:"; \
		echo "https://icalendar.readthedocs.io/en/latest/contribute/documentation/build-check.html#spelling-grammar-and-style"; \
		exit 1; \
	fi

.PHONY: zizmor
zizmor: .venv  ## Run zizmor static analysis on GitHub Actions workflows
	@uv run zizmor $(ZIZMOROPTS) .github/workflows/

.PHONY: doctest
doctest: .venv  ## Test snippets and docstrings in the documentation
	@echo;
	@pytest src/icalendar/tests/test_with_doctest.py

.PHONY: docstring
docstring: .venv  ## Test docstrings are formatted properly
	@echo;
	@pytest -rx src/icalendar/tests/test_docstrings.py

.PHONY: docs-all
docs-all: .venv clean vale doctest docstring html linkcheckbroken  ## Clean docs build, then run vale, doctest, html, and linkcheckbroken

.PHONY: test
test: .venv  ## Run code tests and coverage
	@uv run tox

.PHONY: test-dist
test-dist:  ## Build and test the distribution files
	@src/icalendar/tests/test_create_release.sh
# /test


# development
.PHONY: dev
dev: .venv  ## Install required Python, create Python virtual environment, install package and development requirements

.PHONY: format
format: .venv  ## Format the code base with ruff
	$(RUFFPATH) format
	$(RUFFPATH) check --fix

.PHONY: dep-check
dep-check: .venv  ## Check development requirements for updates
	@uv tree --all-groups --outdated --depth=1 --python-version "$(PYTHON_VERSION)"
# /development

# deployment
.PHONY: rtd-prepare
rtd-prepare:  ## Prepare environment on Read the Docs
	asdf plugin add uv
	asdf install uv latest
	asdf global uv latest

.PHONY: rtd-pr-preview
rtd-pr-preview: rtd-prepare .venv ## Build pull request preview on Read the Docs
	@uvx towncrier build --version=Unreleased --yes
	cd $(DOCS_DIR) && $(SPHINXBUILD) -b html $(ALLSPHINXOPTS) ${READTHEDOCS_OUTPUT}/html/
# /deployment

# release
.PHONY: wo
wo: .venv  ## Generate the Windows to Olson mapping
	@uv run scripts/generate_windows_to_olson_mapping.py
	$(RUFFPATH) format

.PHONY: changes-check
changes-check: dev  ## Check whether the change log will build
	$(TOWNCRIERPATH) check

.PHONY: changes-draft
changes-draft: dev  ## Create a draft of the change log
	@test -n "$(VERSION)" || (echo "VERSION is not set. Run 'export VERSION=x.y.z' first." && exit 1)
	$(TOWNCRIERPATH) build --draft --version ${VERSION} --yes

.PHONY: changes
changes: dev  ## Create the final change log
	@test -n "$(VERSION)" || (echo "VERSION is not set. Run 'export VERSION=x.y.z' first." && exit 1)
	@find src docs -not -path "src/icalendar/tests*" -type f \( -iname \*.py -o -iname \*.rst \) -exec perl -i -pe "s/:: 0\.0\.0/:: $$VERSION/g" {} \;
	$(TOWNCRIERPATH) build --version ${VERSION} --yes

.PHONY: new-version
new-version: dev ## Get the new version to use for a release
	@CURRENT_VERSION=`git tag | sort -V | tail -n 1 | grep -o '[0-9].*'`; \
	if ls news | grep -q '.breaking'; then OPTION=M; elif ls news | grep -q '.feature'; then OPTION=m; else OPTION=p; fi; \
	VERSION=`./scripts/semver -$${OPTION} $$CURRENT_VERSION`; \
	echo "export VERSION=$$VERSION";
# /release
