PLATFORM ?= linux/arm64
REGISTRY ?=
COMMIT := $(shell git rev-parse --short HEAD)$(shell [ -z "$$(git status --porcelain --untracked-files=no)" ] || echo -dirty)
VERSION := $(shell git describe --tags --exact-match --match 'v[0-9]*' 2>/dev/null | sed 's/^v//')
TAG := $(if $(and $(VERSION),$(filter-out %-dirty,$(COMMIT))),$(VERSION),$(COMMIT))
NAME := roborock-controller
IMAGE := $(if $(REGISTRY),$(REGISTRY)/)$(NAME):$(TAG)

.PHONY: lint test image image-name push

lint:
	.venv/bin/ruff check .
	.venv/bin/ruff format --check .

test:
	.venv/bin/pytest -q

image:
	@[ "$(SKIP_TESTS)" = "1" ] || $(MAKE) --no-print-directory lint test
	docker build --pull --no-cache-filter runtime --platform $(PLATFORM) -f docker/Dockerfile -t $(IMAGE) .
	@echo $(IMAGE)

image-name:
	@echo $(IMAGE)

push:
	@case "$(TAG)" in *-dirty) echo "Refusing to push a dirty build: commit first" >&2; exit 1;; esac
	@[ -n "$(REGISTRY)" ] || { echo "Set REGISTRY=<host>" >&2; exit 1; }
	docker push $(IMAGE)
