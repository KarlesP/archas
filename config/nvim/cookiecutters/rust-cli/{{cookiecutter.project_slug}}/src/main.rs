use std::error::Error;
use std::process::ExitCode;

/// Builds the greeting shown for `name`.
fn greeting(name: &str) -> String {
    format!("Hello from {name}")
}

fn run() -> Result<(), Box<dyn Error>> {
    println!("{}", greeting(env!("CARGO_PKG_NAME")));
    Ok(())
}

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("error: {error}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn greeting_names_the_caller() {
        assert_eq!(greeting("demo"), "Hello from demo");
    }
}
