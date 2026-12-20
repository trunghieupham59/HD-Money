APP := .build/HD・Money.app
SOURCES := Sources/main.swift Sources/MoneyAI.swift

.PHONY: build test run
build:
	plutil -lint Info.plist
	mkdir -p .build
	@set -eu; \
	stage=$$(mktemp -d /private/tmp/HDMoney.XXXXXX); \
	app="$$stage/HD・Money.app"; \
	mkdir -p "$$app/Contents/MacOS" "$$app/Contents/Resources"; \
	cp -X Info.plist "$$app/Contents/Info.plist"; \
	cp -X Resources/index.html Resources/hills.png Resources/HDMoney.icns "$$app/Contents/Resources/"; \
	swiftc $(SWIFT_FLAGS) -module-cache-path .build/cache $(SOURCES) -o "$$app/Contents/MacOS/HDMoney"; \
	codesign --force --sign - "$$app"; \
	codesign --verify --strict "$$app"; \
	ditto --norsrc "$$app" "$(APP)"; \
	xattr -d com.apple.FinderInfo "$(APP)" 2>/dev/null || true; \
	codesign --verify "$(APP)"; \
	rm -rf "$$stage"

test:
	node --test Tests/*.test.mjs

run: build
	open "$(APP)"
