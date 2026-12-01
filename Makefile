# Everyday commands. Run `make help` for the list.
SCHEME      := SamBar
PROJECT     := SamBar.xcodeproj
DERIVED     := build/DerivedData
APP         := $(DERIVED)/Build/Products/Release/SamBar.app
DEVELOPER_DIR ?= /Applications/Xcode.app/Contents/Developer
export DEVELOPER_DIR

.PHONY: help project open build release test lint format run install tag clean

help:   ## Show this help
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

project: ## Generate SamBar.xcodeproj from project.yml
	xcodegen generate --quiet

open: project ## Generate and open the project in Xcode
	open $(PROJECT)

build: project ## Debug build
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Debug \
	  -derivedDataPath $(DERIVED) -allowProvisioningUpdates build | xcbeautify 2>/dev/null || \
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Debug \
	  -derivedDataPath $(DERIVED) -allowProvisioningUpdates build -quiet

release: project ## Release build, signed with the development team in Base.xcconfig
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Release \
	  -derivedDataPath $(DERIVED) -allowProvisioningUpdates build -quiet

test: project ## Run unit tests
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -derivedDataPath $(DERIVED) \
	  -allowProvisioningUpdates test -quiet

lint: ## SwiftLint in strict mode
	swiftlint lint --strict

format: ## Apply SwiftFormat
	swiftformat SamBar SamBarTests

run: release ## Build Release and (re)launch it
	-pkill -x SamBar
	open $(APP)

install: release ## Copy the Release build into /Applications and launch it
	-pkill -x SamBar
	rm -rf /Applications/SamBar.app
	ditto $(APP) /Applications/SamBar.app
	open /Applications/SamBar.app

tag: ## Tag a release (make tag VERSION=1.2.0); pushing the tag publishes it via GitHub Actions
	@test -n "$(VERSION)" || { echo "usage: make tag VERSION=x.y.z"; exit 1; }
	git tag -a "v$(VERSION)" -m "SamBar $(VERSION)"
	@echo "Tagged v$(VERSION). Publish with: git push origin v$(VERSION)"

clean: ## Remove build products and the generated project
	rm -rf build $(PROJECT)
