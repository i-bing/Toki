.PHONY: all build test app dmg run clean

all: test dmg

build:
	swift build -c release

test:
	swift test

app:
	./scripts/build_app.sh

dmg: app
	./scripts/package_dmg.sh

run: app
	open dist/Toki.app

clean:
	swift package clean
	rm -rf .build dist
