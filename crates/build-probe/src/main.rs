include!(concat!(env!("OUT_DIR"), "/platform_features.rs"));

fn main() {
    println!("Build environment platform features:");
    for (name, info) in PLATFORM_FEATURES {
        match info {
            Some(f) => println!("  {name}: present (len={}, hash={:#018x})", f.len, f.hash),
            None => println!("  {name}: not set"),
        }
    }
}
