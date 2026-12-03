FROM debian:bookworm-slim AS builder

ENV PATH="/root/.cargo/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git python3 ca-certificates curl \
    libcurl4-openssl-dev libssl-dev libsqlite3-dev zlib1g-dev libpng-dev \
    pkg-config ninja-build \
    && rm -rf /var/lib/apt/lists/* \
    && curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
      | sh -s -- -y --profile minimal --default-toolchain stable

RUN git clone --depth 1 https://github.com/ddnet/ddnet.git /src && \
    cmake -S /src -B /build -GNinja \
      -DCLIENT=OFF \
      -DSERVER=ON \
      -DVULKAN=OFF \
      -DCMAKE_BUILD_TYPE=Release && \
    cmake --build /build -j"$(nproc)"

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    libcurl4 libssl3 libsqlite3-0 zlib1g libpng16-16 ca-certificates \
    && rm -rf /var/lib/apt/lists/* && \
    useradd -m -u 1000 ddnet

COPY --from=builder /build/DDNet-Server /usr/local/bin/DDNet-Server
COPY --from=builder /build/data /opt/ddnet/data

RUN mkdir -p /serverdata && chown -R ddnet:ddnet /serverdata /opt/ddnet
WORKDIR /serverdata
USER ddnet

EXPOSE 8303/udp

ENTRYPOINT ["DDNet-Server"]