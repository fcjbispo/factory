# =============================================================================
# Factory Framework — Locale Build Makefile
# =============================================================================
# Called by parent Makefile to build a single localized artifact.
#
# Inputs:
#   LANG     = locale code (en, pt, ...)
#   VERSION  = Factory version (from src/VERSION)
#   OUTDIR   = output directory (absolute path)
#
# Outputs:
#   $(OUTDIR)/factory-init.sh  — localized shell script
#   $(OUTDIR)/docs/            — localized documentation
#   $(OUTDIR)/guides/          — localized guides
#   $(OUTDIR)/skill/           — localized skill (en_US only)
#
# Requires: envsubst (gettext)
# =============================================================================

LANG    ?= en
VERSION ?= $(shell cat VERSION)
OUTDIR  ?= ../dist/$(LANG)

LOCALE_FILE := locales/$(LANG).env
SCRIPT_SRC  := factory-init.sh
DOCS_SRC    := docs
GUIDES_SRC  := docs/guides
SKILL_SRC   := skill

# All files under docs/ — .md plus the .yaml/.graphql contract templates
DOC_FILES := $(shell find $(DOCS_SRC) -type f 2>/dev/null)
OUT_DOC_FILES := $(patsubst $(DOCS_SRC)/%,$(OUTDIR)/docs/%,$(DOC_FILES))

# Skill files
SKILL_FILES := $(shell find $(SKILL_SRC) -type f 2>/dev/null)
OUT_SKILL_FILES := $(patsubst $(SKILL_SRC)/%,$(OUTDIR)/skill/%,$(SKILL_FILES))

.PHONY: all dirs script docs guides skill

all: dirs script docs guides skill

dirs:
	@mkdir -p $(OUTDIR)/docs $(OUTDIR)/guides $(OUTDIR)/skill/config $(OUTDIR)/skill/references

script: $(OUTDIR)/factory-init.sh

$(OUTDIR)/factory-init.sh: $(SCRIPT_SRC) $(LOCALE_FILE)
	@echo "  Rendering factory-init.sh [$(LANG)]..."
	@{ \
		echo '#!/usr/bin/env bash'; \
		echo '# ============================================================================='; \
		echo '# factory-init.sh'; \
		echo '# Factory project manager — localized build ($(LANG))'; \
		echo '# ============================================================================='; \
		echo ''; \
		echo 'set -euo pipefail'; \
		echo ''; \
		echo '# ─── Embedded Localization ($(LANG)) ───'; \
		cat $(LOCALE_FILE); \
		echo ''; \
		echo '# ─── Configuration ───'; \
		echo 'FACTORY_VERSION="$(VERSION)"'; \
		echo 'FACTORY_ROOT="$$(cd "$$(dirname "$${BASH_SOURCE[0]}")" && pwd)"'; \
		echo 'FACTORY_REPO="$${FACTORY_REPO:-fcjbispo/factory}"'; \
		echo 'FACTORY_RELEASE_REF="$${FACTORY_RELEASE_REF:-v1.4.0}"'; \
		echo 'PROJECTS_DIR="$${FACTORY_PROJECTS_DIR:-$$HOME/Dev/Projects}"'; \
		echo 'TEMPLATES_DIR="$$FACTORY_ROOT/docs/templates"'; \
		echo 'AGENTS_DIR="$$FACTORY_ROOT/docs/agents"'; \
		echo 'GLOBAL_AGENTS_DIR="$$HOME/.claude/agents"'; \
		echo 'CONFIG_FILE=".factory"'; \
		echo ''; \
		sed '1,/^# factory-body-cut$$/d' $(SCRIPT_SRC); \
	} > $@
	@chmod +x $@

docs: $(OUT_DOC_FILES)

$(OUTDIR)/docs/%: $(DOCS_SRC)/% $(LOCALE_FILE)
	@mkdir -p $(dir $@)
	@set -a; . $(LOCALE_FILE); set +a; \
		envsubst '$i18n_' < $< > $@

guides: $(OUTDIR)/guides/FACTORY-GUIDE.md

$(OUTDIR)/guides/FACTORY-GUIDE.md: $(GUIDES_SRC)/FACTORY-GUIDE.md $(LOCALE_FILE)
	@set -a; . $(LOCALE_FILE); set +a; \
		envsubst '$i18n_' < $< > $@

skill: $(OUT_SKILL_FILES)
	@if [ -f $(OUTDIR)/skill/SKILL.md ]; then \
		sed -i 's/^version: ".*"/version: "$(VERSION)"/' $(OUTDIR)/skill/SKILL.md; \
	fi

$(OUTDIR)/skill/%: $(SKILL_SRC)/%
	@mkdir -p $(dir $@)
	@cp -r $< $@
