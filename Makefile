# GAP OS build entry points.
#
# These targets require Docker. For Windows PowerShell, use image/build.ps1.
# Image artifacts live in the Docker volume "gap-os-build" under /work/out.

DOCKER ?= docker
TAG ?= gap-os-build:phase2
VOLUME ?= gap-os-build
GATE_VOLUME ?= gap-os-kwin-validation
GATE_TAG ?= gap-os-build:kwin-gate
ROOT := $(CURDIR)

.PHONY: help build-container image boot export clean-image shell verify gate gate-build gate-run

help:
	@echo "GAP OS build targets"
	@echo "  make build-container  Build the Debian 13 build container"
	@echo "  make image            Build the base disk image"
	@echo "  make boot             Boot the image in QEMU and assert the marker"
	@echo "  make gate             Build the KWin gate image and run the compositor gate"
	@echo "  make gate-build       Build the KWin gate image only"
	@echo "  make gate-run         Run the compositor gate on an existing gate image"
	@echo "  make export           Copy artifacts to ./out"
	@echo "  make shell            Open a shell in the build container"
	@echo "  make clean-image      Remove the build volume"
	@echo "  make verify           Run the Phase 1 documentation checks"

build-container:
	$(DOCKER) build -t $(TAG) image/docker

image: build-container
	$(DOCKER) run --rm --privileged \
	  -v "$(ROOT):/src:ro" \
	  -v "$(VOLUME):/work" \
	  $(TAG) -lc "bash /src/image/scripts/build-base-image.sh"

boot:
	$(DOCKER) run --rm --privileged \
	  -e BOOT_TIMEOUT=$(or $(BOOT_TIMEOUT),300) \
	  -v "$(ROOT):/src:ro" \
	  -v "$(VOLUME):/work" \
	  $(TAG) -lc "bash /src/image/scripts/run-qemu.sh"

export:
	mkdir -p out
	$(DOCKER) run --rm \
	  -v "$(VOLUME):/work" \
	  -v "$(ROOT)/out:/out" \
	  $(TAG) -lc "cp /work/out/gap-os-dev.img /work/out/serial.log /out/ 2>/dev/null || true"

gate: gate-build
	$(MAKE) gate-run

gate-build:
	$(DOCKER) build --build-arg WITH_GATE_GRAPHICS=1 -t $(GATE_TAG) image/docker
	$(DOCKER) run --rm --privileged \
	  -v "$(ROOT):/src:ro" \
	  -v "$(GATE_VOLUME):/work" \
	  $(GATE_TAG) -lc "bash /src/image/scripts/build-desktop-image.sh"

gate-run:
	$(DOCKER) run --rm --privileged \
	  -e GATE_TIMEOUT=$(or $(GATE_TIMEOUT),600) \
	  -v "$(ROOT):/src:ro" \
	  -v "$(GATE_VOLUME):/work" \
	  $(GATE_TAG) -lc "bash /src/image/scripts/run-compositor-gate.sh"

shell:
	$(DOCKER) run --rm -it --privileged \
	  -v "$(ROOT):/src:ro" \
	  -v "$(VOLUME):/work" \
	  $(TAG)

clean-image:
	$(DOCKER) volume rm $(VOLUME) || true

verify:
	bash ./scripts/verify-phase1.sh
