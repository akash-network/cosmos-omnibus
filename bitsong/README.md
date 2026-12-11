# BitSong

| | |
|---|---|
|Version|`v0.21.6`|
|Binary|`bitsongd`|
|Directory|`.bitsongd`|
|ENV namespace|`BITSONGD`|
|Repository|`https://github.com/bitsongofficial/go-bitsong`|
|Image|`ghcr.io/akash-network/cosmos-omnibus:v1.2.51-bitsong-v0.21.6`|

## Examples

- Run on Akash with the [example deploy.yml](./deploy.yml)
- Run with Docker using the [example docker-compose.yml](./docker-compose.yml)

## Chain information

The [Cosmos Chain Registry](https://github.com/cosmos/chain-registry) publishes [up to date chain info](https://raw.githubusercontent.com/cosmos/chain-registry/master/bitsong/chain.json) for BitSong.

This will be used automatically unless overridden with the `CHAIN_JSON` variable (use `0` to disable).
