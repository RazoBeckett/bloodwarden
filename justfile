# Build the blwd binary at the repository root
build:
    cd apps/bloodwarden && blood build -o ../../blwd

# Type-check the workspace
check:
    blood check

# Run the test suite
test:
    blood test

# Lint the workspace
lint:
    blood lint

# Run blwd; pass arguments like `just run user list`
run *args: build
    ./blwd {{args}}

# Install blwd to ~/.local/bin
install: build
    mkdir -p ~/.local/bin && cp blwd ~/.local/bin/blwd && chmod +x ~/.local/bin/blwd

# Remove the built binary
clean:
    rm -f blwd

default: build
