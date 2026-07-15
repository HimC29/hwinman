.PHONY: all clean install

all:
	@if [ ! -d "build" ]; then meson setup build; fi
	ninja -C build

clean:
	rm -rf build

install:
	ninja -C build install
