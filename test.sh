#!/usr/bin/env bash

# Optional: Ensure everything is built first
./build.sh

# 1. Start the target in the background
./target/release/bogotest-target &> /dev/null & 

# 2. Capture the Process ID (PID) of the last command ($!)
TARGET_PID=$!

# 3. Define a cleanup function
cleanup() {
    echo "Stopping target process (PID: $TARGET_PID)..."
    kill $TARGET_PID 2>/dev/null # Suppress error if it's already dead
}

# 4. "Trap" the EXIT signal. 
# This runs 'cleanup' when the script ends, errors out, or you Ctrl+C.
trap cleanup EXIT

# 5. Run the eBPF program
sudo RUST_LOG=info ./target/release/bogotest --pid $TARGET_PID --path ./target/release/bogotest-target
