# Optional Enterprise On-Premise Multi-Stage Dockerfile (~25 MB final image)
FROM rust:1.83-bookworm AS builder
WORKDIR /app
COPY . .
RUN cargo build --release --bin zh-server

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=builder /app/target/release/zh-server /usr/local/bin/zh-server
COPY --from=builder /app/static /app/static
EXPOSE 8080
CMD ["zh-server"]
