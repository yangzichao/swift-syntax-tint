.PHONY: format lint build test dead-code-check verify

format:
	swift format format --in-place --recursive --parallel Package.swift Sources Tests

lint:
	swift format lint --strict --recursive --parallel Package.swift Sources Tests

build:
	swift build -Xswiftc -warnings-as-errors

test:
	swift test -Xswiftc -warnings-as-errors

dead-code-check:
	swift build --build-tests --build-system native --scratch-path .build/periphery -Xswiftc -index-store-path -Xswiftc $(CURDIR)/.build/periphery/index
	periphery scan --skip-build --index-store-path $(CURDIR)/.build/periphery/index --quiet

verify: lint build test dead-code-check
