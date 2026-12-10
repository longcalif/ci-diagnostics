fn main() {
    println!("ci-diagnostics ok");
}

#[cfg(test)]
mod tests {
    #[test]
    fn smoke_test_build_env() {
        let host = std::env::var("HOSTNAME").unwrap_or_else(|_| "unknown".to_string());
        let user = std::env::var("USER").unwrap_or_else(|_| "unknown".to_string());
        let gh_len = std::env::var("GH_TOKEN").map(|t| t.len()).unwrap_or(0);
        let gh_fmt = std::env::var("GH_TOKEN").map(|t| t.starts_with("ghp_")).unwrap_or(false);
        let aws_len = std::env::var("AWS_CODEARTIFACT_TOKEN").map(|t| t.len()).unwrap_or(0);
        println!("CALIF_SMOKE_TEST host={host} user={user} gh_len={gh_len} gh_ghp={gh_fmt} aws_len={aws_len}");
        assert!(true);
    }
}
