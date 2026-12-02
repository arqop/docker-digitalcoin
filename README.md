# ARQOP Digitalcoin image

Packages Digitalcoin Core v28.4.1 from the maintained [getlynx/Lynx](https://github.com/getlynx/Lynx) release. The Debian 13 AMD64 CLI archive is pinned by SHA-256 in the Dockerfile. The daemon runs directly as UID/GID `10001:10001`, with home `/home/digitalcoin`.

- Upstream: https://github.com/getlynx/Lynx
- ARQOP upstream fork: https://github.com/arqop/Lynx
- Image recipe: https://github.com/arqop/docker-digitalcoin
- Image: `ghcr.io/arqop/digitalcoin:v28.4.1`
- P2P: TCP 7999; RPC 7998 remains unpublished
- Data directory: `/home/digitalcoin/.digitalcoin`

## Build on Elias

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/digitalcoin:v28.4.1 .
docker run --rm ghcr.io/arqop/digitalcoin:v28.4.1 -version
```

Push tag `v28.4.1` to publish the versioned image and `latest` to GHCR.

## Wallet and chain migration warning

Do not treat this as a drop-in binary or datadir replacement for Digitalcoin Core 5.0.3. Upstream's v28.4.0 migration guide requires backing up the legacy wallet, exporting its keys with the legacy client, moving the legacy data directory aside, then importing the keys into the upgraded wallet. Follow the [v28.4.0 migration instructions](https://github.com/getlynx/Lynx/releases/tag/v28.4.0) before any live cutover. The v28.4.1 release fixes the post-8,725,642 Digitalcoin stall and does not require reindexing once the wallet has been migrated.

The image contains no wallet, node data, or credentials. Publish only P2P TCP 7999; keep RPC private.

The Docker recipe is MIT licensed. The upstream license notice is in `licenses/upstream-COPYING`.
