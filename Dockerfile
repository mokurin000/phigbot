# build
FROM rust:alpine AS builder

RUN apk add --no-cache musl-dev openssl-dev openssl-libs-static

WORKDIR /app

COPY Cargo.toml Cargo.lock ./
RUN mkdir src && echo "fn main() {}" > src/main.rs
RUN cargo build --release && rm -rf src

COPY src ./src
COPY tips.json ./
RUN touch src/main.rs && cargo build --release


# runtime
FROM scratch

WORKDIR /app
COPY --from=builder /app/target/release/phigbot /app/phigbot
COPY --from=builder /app/tips.json /app/tips.json
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

ENTRYPOINT ["./phigbot"]
