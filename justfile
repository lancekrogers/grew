blood := env("HOME") / ".blood/bin/blood"

# Show available commands
default:
    @just --list

# Download the packages in package.lock
fetch:
    {{blood}} pkg fetch

# Build bin/grew
build: fetch
    mkdir -p bin
    {{blood}} build grew.main -o bin/grew

# Run all tests
test: fetch
    {{blood}} test

# Type-check and lint
check: fetch
    {{blood}} check
    {{blood}} lint

# Build and copy grew to ~/.local/bin
install: build
    mkdir -p ~/.local/bin
    install -m 755 bin/grew ~/.local/bin/grew
