QMAKE ?= qmake6

.PHONY: all run test package install flatpak
all:
	mkdir -p build
	cd build && $(QMAKE) ../vanguard.pro
	$(MAKE) -C build

run: all
	./build/vanguard

test:
	mkdir -p build/test
	cd build/test && $(QMAKE) ../../tests/tests.pro
	$(MAKE) -C build/test
	cd build/test && QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software ./vanguard-tests

package: all
	mkdir -p dist/Vanguard
	install -m 755 build/vanguard install.sh dist/Vanguard/
	install -m 644 LICENSE assets/icon.svg assets/vanguard.desktop dist/Vanguard/
	sed '/assets.*preview.png/d' README.md > dist/Vanguard/README.md
	tar -czf dist/Vanguard-linux-$(shell uname -m).tar.gz -C dist Vanguard

install: package
	./dist/Vanguard/install.sh

flatpak:
	./packaging/flatpak.sh
