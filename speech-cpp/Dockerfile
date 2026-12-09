FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS build
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git cmake g++ ninja-build \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch v0.15.0 https://github.com/nyosegawa/speech.cpp /src \
    && test "$(git -C /src rev-parse HEAD)" = 13bb86b506776965308efc64808303d2fdc37cb7 \
    && git -C /src submodule update --init --depth 1 \
    && test "$(git -C /src/ggml rev-parse HEAD)" = 2e0321200c448d94b3528ff69e432125967a8430
RUN cmake -S /src -B /build -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DGGML_NATIVE=OFF -DGGML_VULKAN=OFF -DGGML_OPENMP=OFF \
      -DGGML_BUILD_TESTS=OFF -DGGML_BUILD_EXAMPLES=OFF -DBUILD_SHARED_LIBS=OFF \
    && cmake --build /build --target speech-cli --parallel 2 \
    && /build/speech --version

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /build/speech /usr/local/bin/speech
COPY --from=build /src/LICENSE /usr/share/doc/speech-cpp/copyright
COPY --from=build /src/ggml/LICENSE /usr/share/doc/speech-cpp/ggml-copyright
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/speech"]
CMD ["--version"]
