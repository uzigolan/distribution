# Registry TLS group image

This branch targets Distribution 3.1.2 on Linux x86-64. Build the binary
with the upstream Go 1.26.8 toolchain:

```sh
CGO_ENABLED=0 GOTOOLCHAIN=go1.26.8 go build -mod=vendor -trimpath \
  -ldflags '-s -w -X github.com/distribution/distribution/v3/version.version=3.1.2-tls-groups' \
  -o bin/registry ./cmd/registry
```

From the repository root, build and export the image:

```sh
REGISTRY_BINARY="$PWD/bin/registry" packaging/tls-groups/export.sh /path/to/output
```

The script requires Docker, gzip, `file` and standard GNU utilities. It creates a
compressed Docker archive and SHA-256 checksum, refusing to overwrite files.
Set `SKIP_IMAGE_BUILD=1` to export an existing matching image. Restore it on
another Linux x86-64 host with:

```sh
sha256sum -c registry-3.1.2-tls-groups-linux-amd64.docker.tar.gz.sha256
docker load -i registry-3.1.2-tls-groups-linux-amd64.docker.tar.gz
```

Configure allowed groups under `http.tls.groups`, or with indexed environment
variables such as `REGISTRY_HTTP_TLS_GROUPS_0=P384`. An unset list keeps Go's
defaults. TLS configuration is described in `docs/content/about/configuration.md`.
