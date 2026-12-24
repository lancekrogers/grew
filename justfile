blood := env("HOME") / ".blood/bin/blood"

# Show available commands
default:
    @just --list

# Build bin/grew
build:
    mkdir -p bin
    {{blood}} build grew.main -o bin/grew

# Run all tests
test:
    {{blood}} test

# Type-check and lint
check:
    {{blood}} check
    {{blood}} lint

# Build and copy grew to ~/.local/bin
install: build
    mkdir -p ~/.local/bin
    install -m 755 bin/grew ~/.local/bin/grew
