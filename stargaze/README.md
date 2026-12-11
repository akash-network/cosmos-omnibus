# Stargaze

| | |
|---|---|
|Version|`v16.0.0`|
|Binary|`starsd`|
|Directory|`.starsd`|
|ENV namespace|`STARSD`|
|Repository|`https://github.com/public-awesome/stargaze`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-stargaze-v16.0.0`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/stargaze/chain.json) for Stargaze.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
