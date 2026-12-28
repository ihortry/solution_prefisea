use axum::{Router, routing::get};
use tokio::net::TcpListener;

// Runs every time someone opens /api/hello
async fn hello() -> &'static str {
    // The version number helps us see each new deploy
    "Hello from the Rust backend, version 2"
}

#[tokio::main]
async fn main() -> std::io::Result<()> {
    // connect the address /api/hello to the function above
    let router = Router::new();
    let app = router.route("/api/hello", get(hello));

    // 0.0.0.0 accept calls from outside the container too
    let listener = TcpListener::bind("0.0.0.0:3000").await?;

    println!("Listening on port 3000");
    axum::serve(listener, app).await?;
    Ok(())
}

// Compile this part only when running tests
#[cfg(test)]
mod tests {
    // Use the functions from the code above
    use super::*;

    // Check that the backend greets the visitor
    #[tokio::test]
    async fn hello_greets_the_visitor() {
        // Ask for the greeting
        let answer = hello().await;
        // The test fails if the answer does not start with "Hello"
        assert!(answer.starts_with("Hello"));
    }
}
