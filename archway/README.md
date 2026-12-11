# Archway

| | |
|---|---|
|Version|`v9.0.0`|
|Binary|`archwayd`|
|Directory|`.archway`|
|ENV namespace|`ARCHWAYD`|
|Repository|`https://github.com/archway-network/archway`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-archway-v9.0.0`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/archway/chain.json) for Archway.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
