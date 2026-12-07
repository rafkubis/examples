FROM ubuntu:24.04 AS dev
RUN apt-get update -y
RUN apt-get install -y build-essential cmake gcc curl git clang-format-18
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"
WORKDIR /app

FROM dev AS build
COPY . .
RUN cmake -S cpp -B build && cmake --build build -j && ctest --test-dir build
RUN cd rust/trait_interface_static && cargo build --release && cargo test

FROM ubuntu:24.04 AS runtime
RUN useradd -r user
COPY --from=build /app/build/bin/ /usr/local/bin/cpp/
COPY --from=build /app/rust/trait_interface_static/target/release/trait_interface_static /usr/local/bin/rust
USER user
WORKDIR /usr/local/bin

