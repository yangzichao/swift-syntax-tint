.PHONY: format ignored-files-check lint build test dead-code-check verify

format:
	swift format format --in-place --recursive --parallel Package.swift Sources Tests

ignored-files-check:
	@ignored="$$(git ls-files --others --ignored --exclude-standard -- Package.swift Sources Tests)"; \
	if [ -n "$$ignored" ]; then echo "Git ignores these package files, so a commit would leave them out:"; echo "$$ignored"; exit 1; fi

lint:
	swift format lint --strict --recursive --parallel Package.swift Sources Tests

build:
	swift build -Xswiftc -warnings-as-errors

test:
	swift test -Xswiftc -warnings-as-errors

dead-code-check:
	swift build --build-tests --build-system native --scratch-path .build/periphery -Xswiftc -index-store-path -Xswiftc $(CURDIR)/.build/periphery/index
	periphery scan --skip-build --index-store-path $(CURDIR)/.build/periphery/index --quiet

verify: ignored-files-check lint build test dead-code-check
