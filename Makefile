CC ?= cc
CFLAGS ?= -O2 -Wall -Wextra -Wpedantic
.PHONY: all test clean pkg
all: build/awdl-manager
build/awdl-manager: src/main.c src/policy.h src/discovery.h src/control.h
	mkdir -p build
	$(CC) $(CFLAGS) -std=c11 -D_DARWIN_C_SOURCE src/main.c -framework CoreFoundation -framework SystemConfiguration -o $@
test: build/test_policy
	./build/test_policy
build/test_policy: tests/test_policy.c src/policy.h
	mkdir -p build
	$(CC) $(CFLAGS) -std=c11 tests/test_policy.c -o $@
pkg:
	/bin/bash packaging/build-pkg.sh
clean:
	rm -rf build
