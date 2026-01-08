use std::{thread, time::Duration};

fn main() {
    println!("Target running. PID: {}", std::process::id());
    println!("Waiting for eBPF probes...");

    loop {
        trigger_hook();
        thread::sleep(Duration::from_secs(1));
    }
}

#[no_mangle]
#[inline(never)]
fn trigger_hook()  {
    println!("Hello");
}
