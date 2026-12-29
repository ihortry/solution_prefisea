use axum::{routing::get, Router};
use tokio::net::TcpListener;

// run every time someione opens /api/hello
async fn hello() -> &'static str {
    "Hello from the Rust backend, version 5"
}

#[tokio::main]
async fn main() -> std::io::Result<()> {
    // connect the address /api/hello to the function abouve
    let router = Router::new();
    let app = router.route("/api/hello", get(hello));

    // 0.0.0.0 accept calls from outside the container too
    let listener = TcpListener::bind("0.0.0.0:3000").await?;

    println!("Listening on port 3000");
    axum::serve(listener, app).await?;
    Ok(())
}