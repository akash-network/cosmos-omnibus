# Kujira

| | |
|---|---|
|Version|`v2.0.0`|
|Binary|`kujirad`|
|Directory|`.kujira`|
|ENV namespace|`KUJIRAD`|
|Repository|`https://github.com/Team-Kujira/core`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-kujira-v2.0.0`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/kujira/chain.json) for Kujira.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
