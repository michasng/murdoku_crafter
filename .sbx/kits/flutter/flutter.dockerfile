FROM debian:trixie-slim AS flutter
ARG FLUTTER_VERSION=3.50.1
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates git curl unzip xz-utils zip \
 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter \
 && /opt/flutter/bin/flutter precache --web --no-android --no-ios --no-linux --no-windows --no-macos --no-fuchsia

FROM nixos/nix:2.35.2 AS tools
ARG PLAYWRIGHT_CORE_VERSION=1.52.0
WORKDIR /src
COPY <<'EOF' flake.nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/ac62194c3917d5f474c1a844b6fd6da2db95077d";
  outputs = { self, nixpkgs }:
    let
      forAll = f: nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
    in {
      packages = forAll (pkgs: {
        default = pkgs.buildEnv {
          name = "flutter-visual-tools";
          paths = with pkgs; [ chromium nodejs curl unzip xz zip ];
        };
      });
    };
}
EOF
RUN nix --extra-experimental-features 'nix-command flakes' build .
RUN mkdir -p /out/nix/store /out/usr/local/bin /out/opt/flutter-visual \
 && cp -a $(nix-store --query --requisites result) /out/nix/store/ \
 && for tool in chromium node npm npx curl unzip xz zip; do \
      ln -s "$(readlink -f result)/bin/$tool" /out/usr/local/bin/$tool; \
    done \
 && PATH="$(readlink -f result)/bin:$PATH" npm install --prefix /out/opt/flutter-visual playwright-core@${PLAYWRIGHT_CORE_VERSION}

FROM scratch
COPY --from=tools /out /
COPY --from=flutter --chown=1000:1000 /opt/flutter /opt/flutter
COPY --chown=1000:1000 flutter_visual_check.js /opt/flutter-visual/check.js
COPY --chmod=755 <<'EOF' /usr/local/bin/flutter-visual-check
#!/bin/sh
exec /usr/local/bin/node /opt/flutter-visual/check.js "$@"
EOF
COPY --chmod=755 <<'EOF' /usr/local/bin/flutter
#!/bin/sh
exec /opt/flutter/bin/flutter "$@"
EOF
COPY --chmod=755 <<'EOF' /usr/local/bin/dart
#!/bin/sh
exec /opt/flutter/bin/dart "$@"
EOF
