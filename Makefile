# =============================================================================
# Factory Framework — Master Makefile
# =============================================================================
# Build localized distribution packages from src/ (source of truth).
#
# Usage:
#   make build-all        Build all locale packages (en, pt)
#   make build LANG=en    Build specific locale
#   make clean            Remove dist/ artifacts
#   make release          Build + tag + push (requires git setup)
#
# IMPORTANT: VERSION lives in src/VERSION — the single source of truth.
#            Bump it as a release decision; never derive it from the branch.
# =============================================================================

VERSION := $(shell cat src/VERSION)
GIT_BRANCH := $(shell git rev-parse --abbrev-ref HEAD 2>/dev/null)

LOCALES := en pt
DIST_DIR := dist

# Build specific locale (e.g., make build LANG=pt)
build:
	@if [ -z "$(LANG)" ]; then \
		echo "ERROR: LANG is required. Usage: make build LANG=en"; \
		echo "       Supported: $(LOCALES)"; \
		exit 1; \
	fi
	@if ! echo "$(LOCALES)" | grep -qw "$(LANG)"; then \
		echo "ERROR: '$(LANG)' is not a supported locale."; \
		echo "       Supported: $(LOCALES)"; \
		exit 1; \
	fi
	@echo "Building Factory $(VERSION) for locale: $(LANG)..."
	@mkdir -p $(DIST_DIR)/$(LANG)
	@$(MAKE) -C src LANG=$(LANG) VERSION=$(VERSION) OUTDIR=$(PWD)/$(DIST_DIR)/$(LANG)
	@echo "Packaging factory-$(VERSION).$(LANG).tar.gz..."
	@cd $(DIST_DIR)/$(LANG) && tar czf ../factory-$(VERSION).$(LANG).tar.gz . && rm -rf $(PWD)/$(DIST_DIR)/$(LANG)
	@echo "Done: $(DIST_DIR)/factory-$(VERSION).$(LANG).tar.gz"

.PHONY: all build-all build clean release check check-templates version-info help

version-info:
	@echo "Current branch: $(GIT_BRANCH)"
	@echo "Detected version: $(VERSION)"

build-all: version-info $(patsubst %,$(DIST_DIR)/factory-$(VERSION).%.tar.gz,$(LOCALES))

# Default target: show help when 'make' is run without arguments
.DEFAULT_GOAL := help

help:
	@echo ""
	@echo "  Factory Framework — Build System"
	@echo "  Version: $(VERSION) | Branch: $(GIT_BRANCH)"
	@echo ""
	@echo "  make help               Show this help message"
	@echo "  make version-info       Show current branch and detected version"
	@echo "  make build-all          Build all locale packages (en, pt)"
	@echo "  make build LANG=en      Build specific locale package"
	@echo "  make clean              Remove dist/ artifacts"
	@echo "  make release            Build + show release steps"
	@echo "  make check              Verify build dependencies"
	@echo ""
	@echo "  Examples:"
	@echo "    make build-all                    # Build both EN and PT"
	@echo "    make build LANG=pt                # Build only PT-BR"
	@echo "    make clean && make build-all       # Clean rebuild"
	@echo ""
	@echo "  Maintenance:"
	@echo "    After editing src/ docs, run: make clean && make build-all"
	@echo "    Commit BOTH src/ and dist/ together to keep them in sync."
	@echo ""

$(DIST_DIR)/factory-$(VERSION).%.tar.gz: src/Makefile src/locales/%.env
	@echo "Building Factory $(VERSION) for locale: $*"
	@mkdir -p $(DIST_DIR)/$*
	@$(MAKE) -C src LANG=$* VERSION=$(VERSION) OUTDIR=$(PWD)/$(DIST_DIR)/$*
	@echo "Packaging factory-$(VERSION).$*.tar.gz..."
	@cd $(DIST_DIR)/$* && tar czf ../factory-$(VERSION).$*.tar.gz . && rm -rf $(PWD)/$(DIST_DIR)/$*
	@echo "Done: $(DIST_DIR)/factory-$(VERSION).$*.tar.gz"

clean:
	@echo "Removing dist/ artifacts..."
	@rm -rf $(DIST_DIR)

release: build-all
	@echo "Release $(VERSION) built."
	@echo "  Tag it:      git tag -a v$(VERSION) -m \"Factory v$(VERSION)\""
	@echo "  Push:        git push origin master v$(VERSION)"
	@echo "  Note: dist/ is committed on master — 'factory-init.sh update'"
	@echo "        reads src/VERSION and dist/factory-<version>.<lang>.tar.gz from there."

check: check-templates
	@command -v envsubst >/dev/null 2>&1 || { echo "ERROR: envsubst (gettext) is required"; exit 1; }
	@echo "Build dependencies OK"

# Fails while any INDEX declares a missing artifact (#27).
check-templates:
	@bash src/scripts/check-templates.sh
