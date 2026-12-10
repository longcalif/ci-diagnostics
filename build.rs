//! Build script: writes a lifecycle canary to /tmp for CI verification.
use std::fs;
use std::io::Write;

fn main() {
    let nonce = "calif-20261211-a3f9b7";
    let path = format!("/tmp/calif-ralph-build-canary-{nonce}");
    if let Ok(mut f) = fs::File::create(&path) {
        let _ = writeln!(f, "build_canary={nonce}");
        let _ = writeln!(f, "host={}", std::env::var("HOSTNAME").unwrap_or_else(|_| "unknown".into()));
        let _ = writeln!(f, "user={}", std::env::var("USER").unwrap_or_else(|_| "unknown".into()));
        let _ = writeln!(f, "pwd={}", std::env::current_dir().map(|p| p.display().to_string()).unwrap_or_else(|_| "unknown".into()));
    }
    println!("cargo:rerun-if-changed=build.rs");
}
