# Canto

| | |
|---|---|
|Version|`v8.1.1`|
|Binary|`cantod`|
|Directory|`.cantod`|
|ENV namespace|`CANTOD`|
|Repository|`https://github.com/Canto-Network/Canto`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-canto-v8.1.1`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/canto/chain.json) for Canto.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
