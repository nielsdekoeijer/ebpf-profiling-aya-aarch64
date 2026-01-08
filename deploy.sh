./cross.sh
scp -r target/aarch64-unknown-linux-musl/release/bogotest root@192.168.1.143:
scp -r target/aarch64-unknown-linux-musl/release/bogotest-target root@192.168.1.143:
ssh root@192.168.1.143
