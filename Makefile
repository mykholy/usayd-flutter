# Developer shortcuts for usayd-flutter. Run `make` to list them.
# The quality and build targets run the same commands as .github/workflows
# (ci.yml, flavor-builds.yml, ios-flavor-builds.yml).
#
# Variables (set them on the command line):
#   FLAVOR   dev | staging | prod (default: dev)
#   DEVICE   device id for `run`, from `flutter devices` (default: Flutter asks)
#   ARGS     extra flags for flutter run/build/test, for example
#            ARGS='--dart-define=DEV_API_BASE_URL=https://host/api/v1'
#            (or put the defines in config/<flavor>/dart_defines.json, which
#            run/apk/ios-sim pass automatically; see config/README.md)
#   FLUTTER  Flutter executable (default: .fvm/flutter_sdk/bin/flutter if
#            present, otherwise `flutter` on PATH)
#
# Examples:
#   make ci                                 # what Flutter CI runs
#   make run FLAVOR=staging DEVICE=emulator-5554
#   make test ARGS=test/unit/telemetry      # one folder only
#   make apk FLAVOR=prod

SHELL := /bin/bash
.DEFAULT_GOAL := help
# Targets call tools that share build/ and .dart_tool/: never run them in parallel.
.NOTPARALLEL:

FLAVORS := dev staging prod
FLAVOR ?= dev
DEVICE ?=
ARGS ?=
BASE ?= dev

ifneq ($(wildcard .fvm/flutter_sdk/bin/flutter),)
FLUTTER ?= .fvm/flutter_sdk/bin/flutter
else
FLUTTER ?= flutter
endif

# Use the Dart that ships with $(FLUTTER). The `dart` on PATH can belong to a
# different SDK, and `dart format` output changes between Dart versions, so a
# file formatted with it can still fail the CI format check.
DART ?= $(shell p="$$(command -v $(FLUTTER))" && echo "$$(dirname "$$(readlink -f "$$p")")/dart" || echo dart)

ENTRY = lib/main_$(FLAVOR).dart
DEFINES_FILE = config/$(FLAVOR)/dart_defines.json
DEFINES = $(if $(wildcard $(DEFINES_FILE)),--dart-define-from-file=$(DEFINES_FILE))
check-flavor = $(if $(filter $(FLAVOR),$(FLAVORS)),,$(error FLAVOR must be one of: $(FLAVORS) (got '$(FLAVOR)')))

.PHONY: help deps firebase-config config-check setup versions \
	format format-check analyze test test-fast goldens goldens-update ci review l10n \
	run run-dev run-staging run-prod apk ios-sim builds \
	icons splash clean reset

help: ## Show this list
	@echo "Usage: make <target> [FLAVOR=dev|staging|prod] [DEVICE=<id>] [ARGS='<extra flags>']"
	@awk 'BEGIN {FS = ":.*## "} /^##@/ {printf "\n%s\n", substr($$0, 5)} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-16s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Setup

deps: ## Install packages (flutter pub get)
	$(FLUTTER) pub get

firebase-config: ## Download the Firebase config files into config/<flavor>/ (needs `firebase login`)
	bash scripts/firebase/fetch_config.sh

config-check: ## Show which local config files (git-ignored, config/) are present for each flavor
	@for f in $(FLAVORS); do \
	  echo "$$f:"; \
	  for file in google-services.json GoogleService-Info.plist dart_defines.json; do \
	    if [ -f "config/$$f/$$file" ]; then state=ok; \
	    elif [ "$$file" = dart_defines.json ]; then state="missing (optional)"; \
	    else state="MISSING (Firebase stays off; make firebase-config)"; fi; \
	    printf '  %-26s %s\n' "$$file" "$$state"; \
	  done; \
	done
	@if [ -f config/signing/key.properties ]; then s=ok; \
	elif [ -f android/key.properties ]; then s="ok (old location android/key.properties)"; \
	else s="missing (release builds stay unsigned)"; fi; \
	echo "signing:"; printf '  %-26s %s\n' key.properties "$$s"

setup: deps firebase-config ## First-time setup: packages, then Firebase config into config/

versions: ## Show the Flutter and Dart that make uses, and the version pinned in .fvmrc
	@pinned="$$(sed -n 's/.*"flutter": *"\([^"]*\)".*/\1/p' .fvmrc)"; \
	actual="$$($(FLUTTER) --version --machine 2>/dev/null | sed -n 's/.*"frameworkVersion": *"\([^"]*\)".*/\1/p')"; \
	echo "Flutter: $$actual ($(FLUTTER)), pinned in .fvmrc: $$pinned"; \
	echo "Dart:    $$($(DART) --version 2>&1) ($(DART))"; \
	if [ "$$actual" != "$$pinned" ]; then echo "warning: Flutter $$actual does not match .fvmrc ($$pinned)" >&2; fi

##@ Quality (the same steps as CI)

format: ## Format all Dart code
	$(DART) format .

format-check: ## Fail if any file is not formatted (CI step)
	$(DART) format --output=none --set-exit-if-changed .

analyze: ## Static analysis (CI step)
	$(FLUTTER) analyze

test: ## Run all tests, goldens included (CI step). ARGS=<path> runs a subset
	$(FLUTTER) test $(ARGS)

test-fast: ## Run the tests without the golden screenshots
	$(FLUTTER) test --exclude-tags golden $(ARGS)

goldens: ## Run only the golden screenshot tests
	$(FLUTTER) test --tags golden

goldens-update: ## Re-record the golden baselines for this OS
	$(FLUTTER) test --tags golden --update-goldens

ci: deps format-check analyze test ## Everything Flutter CI runs, in the same order

review: ## Run the PR review gate on your commits since origin/dev (BASE=<branch> to change); no external AI call
	git fetch -q origin $(BASE)
	@BASE_SHA="$$(git merge-base origin/$(BASE) HEAD)" HEAD_SHA="$$(git rev-parse HEAD)" \
	ALLOW_EXTERNAL_AI_REVIEW=no python3 -I automation/pr_review.py >/dev/null; code=$$?; \
	python3 -I -c 'import json; d = json.load(open("review_output.json")); print("Review gate:", d["status"], "-", d["error"] or "no findings"); [print("  -", f) for f in d["findings"]]'; \
	exit $$code

l10n: ## Regenerate localizations from the ARB files (lib/core/l10n/arb)
	$(FLUTTER) gen-l10n

##@ Run and build (FLAVOR=dev|staging|prod)

run: ## Run the app on a device or simulator
	$(check-flavor)
	$(FLUTTER) run --flavor $(FLAVOR) -t $(ENTRY) $(if $(DEVICE),-d $(DEVICE)) $(DEFINES) $(ARGS)

run-dev: ## Same as make run FLAVOR=dev
	@$(MAKE) --no-print-directory run FLAVOR=dev

run-staging: ## Same as make run FLAVOR=staging
	@$(MAKE) --no-print-directory run FLAVOR=staging

run-prod: ## Same as make run FLAVOR=prod
	@$(MAKE) --no-print-directory run FLAVOR=prod

apk: ## Android debug APK, built the way CI builds it
	$(check-flavor)
	$(FLUTTER) build apk --debug --flavor $(FLAVOR) -t $(ENTRY) $(DEFINES) $(ARGS)

ios-sim: ## Unsigned iOS simulator app, built the way CI builds it (macOS only)
	$(check-flavor)
	$(FLUTTER) build ios --simulator --debug --no-codesign --flavor $(FLAVOR) -t $(ENTRY) $(DEFINES) $(ARGS)

builds: ## All CI flavor builds: three APKs and three iOS simulator apps (slow)
	@set -e; for f in $(FLAVORS); do $(MAKE) --no-print-directory apk FLAVOR=$$f; done
	@set -e; for f in $(FLAVORS); do $(MAKE) --no-print-directory ios-sim FLAVOR=$$f; done

##@ Generated assets

# flutter_launcher_icons 0.14.4 also sets the boolean Xcode setting
# ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS to "AppIcon";
# the second command puts it back to YES.
icons: ## Regenerate the launcher icons (flutter_launcher_icons.yaml)
	$(DART) run flutter_launcher_icons
	perl -pi -e 's/(ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = )AppIcon;/$${1}YES;/' ios/Runner.xcodeproj/project.pbxproj

splash: ## Regenerate the native splash screen (flutter_native_splash.yaml)
	$(DART) run flutter_native_splash:create

##@ Housekeeping

clean: ## flutter clean, and delete golden failure diffs
	$(FLUTTER) clean
	rm -rf test/golden/failures

reset: clean deps ## Clean, then install packages again
