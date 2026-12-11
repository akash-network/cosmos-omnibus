# Crescent

| | |
|---|---|
|Version|`v4.2.0`|
|Binary|`crescentd`|
|Directory|`.crescent`|
|ENV namespace|`CRESCENTD`|
|Repository|`https://github.com/crescent-network/crescent`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-crescent-v4.2.0`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/crescent/chain.json) for Crescent.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
