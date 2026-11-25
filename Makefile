APP = Snip.app

.PHONY: install run test lint app clean

app:
	swift build -c release
	mkdir -p $(APP)/Contents/MacOS
	cp .build/release/Snip $(APP)/Contents/MacOS/
	cp Resources/Info.plist $(APP)/Contents/
	codesign --force --sign - $(APP)

install: app
	rm -rf /Applications/Snip.app && cp -R $(APP) /Applications/

run: app
	open $(APP)

test:
	swift test

lint:
	swift build -Xswiftc -warnings-as-errors

clean:
	rm -rf .build $(APP)
