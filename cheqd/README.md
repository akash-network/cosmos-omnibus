# Cheqd

| | |
|---|---|
|Version|`0.6.9`|
|Binary|`cheqd-noded`|
|Directory|`.cheqdnode`|
|ENV namespace|`CHEQD_NODED`|
|Repository|`https://github.com/cheqd/cheqd-node`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-cheqd-0.6.9`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/cheqd/chain.json) for Cheqd.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
