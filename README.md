# ARQOP Digitalcoin image

[![Image build](https://github.com/arqop/docker-digitalcoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-digitalcoin/actions/workflows/publish.yml)

Packages Digitalcoin Core v28.4.1 from the maintained [getlynx/Lynx](https://github.com/getlynx/Lynx) release. The Debian 13 AMD64 CLI archive is pinned by SHA-256 in the Dockerfile. The daemon runs directly as UID/GID `10001:10001`, with home `/home/digitalcoin`.

- Upstream: https://github.com/getlynx/Lynx
- ARQOP upstream fork: https://github.com/arqop/Lynx
- Image recipe: https://github.com/arqop/docker-digitalcoin
- Image: `ghcr.io/arqop/digitalcoin:v28.4.1-arqop1`
- P2P: TCP 7999; RPC 7998 remains unpublished
- Data directory: `/home/digitalcoin/.digitalcoin`

## Build on Elias

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/digitalcoin:v28.4.1-arqop1 .
docker run --rm ghcr.io/arqop/digitalcoin:v28.4.1-arqop1 -version
```

Push tag `v28.4.1` to publish the versioned image and `latest` to GHCR.

## Wallet and chain migration warning

Do not treat this as a drop-in binary or datadir replacement for Digitalcoin Core 5.0.3. Upstream's v28.4.0 migration guide requires backing up the legacy wallet, exporting its keys with the legacy client, moving the legacy data directory aside, then importing the keys into the upgraded wallet. Follow the [v28.4.0 migration instructions](https://github.com/getlynx/Lynx/releases/tag/v28.4.0) before any live cutover. The v28.4.1 release fixes the post-8,725,642 Digitalcoin stall and does not require reindexing once the wallet has been migrated.

The image contains no wallet, node data, or credentials. Publish only P2P TCP 7999; keep RPC private.

The Docker recipe is MIT licensed. The upstream license notice is in `licenses/upstream-COPYING`.

## RPC credentials and access

The daemon reads unique `DIGITALCOIN_RPC_USER` and `DIGITALCOIN_RPC_PASSWORD` values from the parent `/mnt/disk6/arqop/.env` through read-only Compose secrets. Its entrypoint applies them to `/home/digitalcoin/.digitalcoin/digitalcoin.conf` at startup and keeps that file at mode 0600. RPC is restricted to loopback and the dedicated `10.240.15.0/24` backend network; RPC is not published on the host. P2P remains published on the coin's existing port. To rotate credentials, update those two values in the root `.env` and recreate `digitalcoin` with `docker compose up -d digitalcoin` from `/mnt/disk6/arqop`; a plain container restart does not refresh Compose secrets.
