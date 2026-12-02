.PHONY: format ignored-files-check lint analyze build test sanitizer-test docs-check api-check dead-code-check tool-check verify \
	properties fuzz mutation-test

STRICT_FLAGS = \
	-Xswiftc -warnings-as-errors \
	-Xswiftc -strict-memory-safety \
	-Xswiftc -require-explicit-sendable \
	-Xswiftc -enable-upcoming-feature -Xswiftc NonisolatedNonsendingByDefault \
	-Xswiftc -enable-upcoming-feature -Xswiftc InferIsolatedConformances \
	-Xswiftc -enable-upcoming-feature -Xswiftc ImmutableWeakCaptures \
	-Xswiftc -Xfrontend -Xswiftc -warn-long-function-bodies=500 \
	-Xswiftc -Xfrontend -Xswiftc -warn-long-expression-type-checking=500
SLOW_SUITES = --skip ScanningSpeedTests --skip RepeatedPieceGrowthTests
SYMBOL_GRAPHS = $(CURDIR)/.build/symbol-graphs
SEED ?= $(shell date +%s)
PROPERTY_SCALE ?= 50
FUZZ_SECONDS ?= 60
MUTATION_WORKERS ?= 2
MUTATION_TOOL = Tools/MutationTesting
MUTATION_TOOL_FILES = $(MUTATION_TOOL)/Package.swift $(MUTATION_TOOL)/Sources
MUTATION_TOOL_BUILD = swift build --package-path $(MUTATION_TOOL) --build-system native --scratch-path $(MUTATION_TOOL)/.build/native

format:
	swift format format --in-place --recursive --parallel Package.swift Sources Tests $(MUTATION_TOOL_FILES)

ignored-files-check:
	@ignored="$$(git ls-files --others --ignored --exclude-standard -- Package.swift Sources Tests $(MUTATION_TOOL_FILES))"; \
	if [ -n "$$ignored" ]; then echo "Git ignores these package files, so a commit would leave them out:"; echo "$$ignored"; exit 1; fi

lint:
	swift format lint --strict --recursive --parallel Package.swift Sources Tests $(MUTATION_TOOL_FILES)
	swiftlint lint --strict --quiet

analyze:
	rm -rf .build/analyze
	swift build --build-tests --build-system native --scratch-path .build/analyze -v > .build/analyze.log
	swiftlint analyze --strict --quiet --compiler-log-path .build/analyze.log

build:
	swift build $(STRICT_FLAGS)

test:
	swift test $(STRICT_FLAGS) --skip ScanningSpeedTests
	swift test $(STRICT_FLAGS) --filter ScanningSpeedTests

sanitizer-test:
	swift test --scratch-path .build/address-sanitizer --sanitize=address --sanitize=undefined $(SLOW_SUITES)
	swift test --scratch-path .build/thread-sanitizer --sanitize=thread $(SLOW_SUITES)

docs-check:
	rm -rf .build/docs $(SYMBOL_GRAPHS) && mkdir -p $(SYMBOL_GRAPHS)
	swift build --target SyntaxTint --scratch-path .build/docs \
		-Xswiftc -emit-symbol-graph -Xswiftc -emit-symbol-graph-dir -Xswiftc $(SYMBOL_GRAPHS)
	xcrun docc convert --additional-symbol-graph-dir $(SYMBOL_GRAPHS) --fallback-display-name SyntaxTint \
		--fallback-bundle-identifier io.github.yangzichao.SyntaxTint --output-path .build/docs-archive --warnings-as-errors --analyze

api-check:
	swift package diagnose-api-breaking-changes "$$(git describe --tags --abbrev=0)" --products SyntaxTint

dead-code-check:
	swift build --build-tests --build-system native --scratch-path .build/periphery -Xswiftc -index-store-path -Xswiftc $(CURDIR)/.build/periphery/index
	periphery scan --skip-build --index-store-path $(CURDIR)/.build/periphery/index --quiet

tool-check:
	find $(MUTATION_TOOL)/Sources -name '*.swift' -exec touch {} +
	mkdir -p $(MUTATION_TOOL)/.build
	$(MUTATION_TOOL_BUILD) -v > $(MUTATION_TOOL)/.build/native.log
	swiftlint analyze --strict --quiet --compiler-log-path $(MUTATION_TOOL)/.build/native.log
	cd $(MUTATION_TOOL) && periphery scan --skip-build --relative-results --strict --disable-update-check --quiet \
		--index-store-path "$$(swift build --build-system native --scratch-path .build/native --show-bin-path)/index/store"

verify: ignored-files-check lint analyze build test sanitizer-test docs-check api-check dead-code-check tool-check

properties:
	SYNTAX_TINT_SEED=$(SEED) SYNTAX_TINT_PROPERTY_SCALE=$(PROPERTY_SCALE) swift test --filter Properties

fuzz:
	SYNTAX_TINT_SEED=$(SEED) SYNTAX_TINT_FUZZ_SECONDS=$(FUZZ_SECONDS) swift test --scratch-path .build/address-sanitizer \
		--sanitize=address --sanitize=undefined --filter 'MutationalFuzzTests|RepeatedPieceGrowthTests'

mutation-test:
	$(MUTATION_TOOL_BUILD)
	"$$($(MUTATION_TOOL_BUILD) --show-bin-path)/mutation-test" --package $(CURDIR) --workers $(MUTATION_WORKERS) $(MUTATION_ARGS)
