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
#   $(OUTDIR)/skills/          — the factory-* skills (factory follows VERSION)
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
SKILL_SRC   := skills
SCRIPTS_SRC := scripts

# All files under docs/ — .md plus the .yaml/.graphql contract templates
DOC_FILES := $(shell find $(DOCS_SRC) -type f 2>/dev/null)
OUT_DOC_FILES := $(patsubst $(DOCS_SRC)/%,$(OUTDIR)/docs/%,$(DOC_FILES))

# Skill files
SKILL_FILES := $(shell find $(SKILL_SRC) -type f 2>/dev/null)
OUT_SKILL_FILES := $(patsubst $(SKILL_SRC)/%,$(OUTDIR)/skills/%,$(SKILL_FILES))

# Helper scripts shipped so a project can run the template guard
SCRIPTS_FILES := $(shell find $(SCRIPTS_SRC) -type f 2>/dev/null)
OUT_SCRIPTS_FILES := $(patsubst $(SCRIPTS_SRC)/%,$(OUTDIR)/scripts/%,$(SCRIPTS_FILES))

.PHONY: all dirs script docs guides skill scripts

all: dirs script docs guides skill scripts

dirs:
	@mkdir -p $(OUTDIR)/docs $(OUTDIR)/guides $(OUTDIR)/skills $(OUTDIR)/scripts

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

# envsubst só substitui os nomes listados no SHELL-FORMAT; '$i18n_' não é prefixo.
# Monta a lista real a partir das chaves do locale.
I18N_VARS = $(shell grep -oE '^i18n_[a-zA-Z0-9_]*=' $(LOCALE_FILE) | tr -d '=' | sed 's/.*/$${&}/' | tr '\n' ' ')

$(OUTDIR)/docs/%: $(DOCS_SRC)/% $(LOCALE_FILE)
	@mkdir -p $(dir $@)
	@set -a; . $(LOCALE_FILE); set +a; \
		envsubst '$(I18N_VARS)' < $< > $@

guides: $(OUTDIR)/guides/FACTORY-GUIDE.md

$(OUTDIR)/guides/FACTORY-GUIDE.md: $(GUIDES_SRC)/FACTORY-GUIDE.md $(LOCALE_FILE)
	@set -a; . $(LOCALE_FILE); set +a; \
		envsubst '$(I18N_VARS)' < $< > $@

skill: $(OUT_SKILL_FILES)
	@if [ -f $(OUTDIR)/skills/factory/SKILL.md ]; then \
		sed -i 's/^version: ".*"/version: "$(VERSION)"/' $(OUTDIR)/skills/factory/SKILL.md; \
	fi

$(OUTDIR)/skills/%: $(SKILL_SRC)/%
	@mkdir -p $(dir $@)
	@cp -r $< $@

scripts: $(OUT_SCRIPTS_FILES)

$(OUTDIR)/scripts/%: $(SCRIPTS_SRC)/%
	@mkdir -p $(dir $@)
	@cp -r $< $@
	@chmod +x $@
