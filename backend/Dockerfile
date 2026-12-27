# Stage 1: start from an image that has the Rust compiler
FROM rust:1-bookworm AS build
# Work inside the /app folder
WORKDIR /app
# Copy the backend code into the image
COPY . .
# Compile a fast, finished version of the program
RUN cargo build --release

# Stage 2: start again from a small Linux image without the compiler
FROM debian:bookworm-slim
# Take only the finished program from stage 1
COPY --from=build /app/target/release/backend /backend
# Run as a normal user, not as root, which is safer
USER 1000
# Start the program when the container starts
CMD ["/backend"]
