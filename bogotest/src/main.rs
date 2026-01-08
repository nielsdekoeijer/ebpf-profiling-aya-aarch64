use aya::programs::UProbe;
use clap::Parser;
#[rustfmt::skip]
use log::{debug, warn, error, info};
use tokio::signal;

#[derive(Debug, Parser)]
struct Opt {
    #[clap(short, long)]
    pid: u32,
    #[clap(short, long)]
    path: String, 
}

#[tokio::main]
async fn main() -> anyhow::Result<()> {
    let opt = Opt::parse();

    env_logger::init();

    let rlim = libc::rlimit {
        rlim_cur: libc::RLIM_INFINITY,
        rlim_max: libc::RLIM_INFINITY,
    };
    let ret = unsafe { libc::setrlimit(libc::RLIMIT_MEMLOCK, &rlim) };
    if ret != 0 {
        debug!("remove limit on locked memory failed, ret is: {ret}");
    }

    let mut ebpf = aya::Ebpf::load(aya::include_bytes_aligned!(concat!(
        env!("OUT_DIR"),
        "/bogotest"
    )))?;

    // this is fucking crazy
    match aya_log::EbpfLogger::init(&mut ebpf) {
        Err(e) => {
            warn!("failed to initialize eBPF logger: {e}");
        }
        Ok(logger) => {
            let mut logger =
                tokio::io::unix::AsyncFd::with_interest(logger, tokio::io::Interest::READABLE)?;
            tokio::task::spawn(async move {
                loop {
                    let mut guard = logger.readable_mut().await.unwrap();
                    guard.get_inner_mut().flush();
                    guard.clear_ready();
                }
            });
        }
    }


    let Opt { pid, path } = opt;
    log::error!("Running with pid '{pid}'");
    log::error!("Running with path '{path}'");

    let full_path = std::fs::canonicalize(path)?;
    log::error!("Running with full path '{full_path:?}'");

    let program: &mut UProbe = ebpf.program_mut("bogotest").unwrap().try_into()?;
    program.load()?;

    program.attach(
        "trigger_hook", 
        full_path, 
        Some(pid)
    )?;


    let ctrl_c = signal::ctrl_c();
    println!("Waiting for Ctrl-C...");
    ctrl_c.await?;
    println!("Exiting...");

    Ok(())
}
