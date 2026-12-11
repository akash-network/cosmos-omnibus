# Lum Network

| | |
|---|---|
|Version|`v1.6.7`|
|Binary|`lumd`|
|Directory|`.lumd`|
|ENV namespace|`LUMD`|
|Repository|`https://github.com/lum-network/chain`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-lumnetwork-v1.6.7`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/lumnetwork/chain.json) for Lum Network.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
