# Cosmos Omnibus

Docker images and Akash/Docker Compose examples for running Cosmos SDK nodes. One shared `Dockerfile` and `entrypoint.sh`, built per project.

## Layout
- `<project>/build.yml` is the source of truth for each chain: `VERSION`, `REPOSITORY`, `BUILD_METHOD` (`source` or `binary`), `BINARY_URL`, `GOLANG_VERSION`, etc. Defaults are the `ARG`s in `Dockerfile`.
- `<project>/README.md`, `deploy.yml` and `docker-compose.yml` are **generated** by `document.sh` from `build.yml` plus `_templates/`. Don't hand-edit structure there; version bumps via the scripts are fine.
- `generic/` is the runtime-download image (no project version).
- `_templates/` and `_examples/` use the **Akash** image, so Akash version bumps touch them too.
- `tests/` has shell tests for the entrypoint scripts.

## Images
`ghcr.io/akash-network/cosmos-omnibus:<omnibus-version>-<project>-<project-version>`, e.g. `v1.2.50-akash-v2.3.0`. The omnibus version in docs comes from `OMNIBUS_IMAGE` in `document.sh`.

## Scripts
- `./update-project-version.sh <project> <old> <new>` bumps one chain's version everywhere (including Akash-wide refs).
- `./bump-omnibus-version.sh <vX.Y.Z>` bumps the omnibus version in `document.sh` and every image reference.
- `./document.sh [dirs…]` regenerates project docs (needs `jq`, network, and [mikefarah's `yq` v4](https://github.com/mikefarah/yq), not the Python `yq` some Linux distros ship).
- Scripts run on both macOS and Linux, so use `sed_inplace` (not `sed -i`) for in-place edits.

## Remotes
- `upstream` is `akash-network/cosmos-omnibus`, the real repo. Base branches on `upstream/master` and push tags here. Releases, PRs and Actions runs live here, so pass `-R akash-network/cosmos-omnibus` to `gh`; no default repo is set.
- `origin` is the maintainer's fork, which update and docs branches are pushed to. PRs are opened from it with `--head "${FORK_OWNER}:<branch>"`, where `FORK_OWNER=$(gh repo view "$(git remote get-url origin)" --json owner --jq .owner.login)` (currently `eco-stake`).
- `origin/master` is usually stale, so don't use it.

## Workflow
Skills in `.agents/skills/` cover each stage: `update-chain` (one chain → PR, waits for CI), `release-candidate` (release branch, RC tag, pre-release images on PRs) and `release` (final release and docs). `.claude/skills` is a symlink to that directory, and `CLAUDE.md` just imports this file.

- **Chain update:** branch `update-<project>-<version>` from `upstream/master`. Commit `Update <Name> to <version>`. Open a PR to master with an empty body. Done once the PR's CI passes; several chains can be updated before the next RC.
- **Release branches:** `release-vX.Y.Z` are local only and never pushed.
- **RCs:** `/release-candidate` continues the open release branch, or starts one by bumping the patch of the latest release. It merges every open chain-update PR with passing CI into it (`--no-ff`). Then it pushes a lightweight tag `vX.Y.Z-rcN`, only the tag. Any `v*` tag push runs `publish.yml`, which builds every project. After publish, each PR's description gets a `Pre-release image:` line with its `vX.Y.Z-rcN-<project>-<version>` image, which is replaced on each new RC.
- **Final release (`/release`):** squash-merge the update PRs (the repo only allows squash), then `gh release create -R akash-network/cosmos-omnibus vX.Y.Z --target <master sha> --generate-notes`. That tags master and publishes.
- **Removing a chain:** when the chain registry marks a chain `killed` (`document.sh` warns `Chain is not live (killed)`), open one PR per chain. Use branch `remove-<project>` from `upstream/master`, delete the `<project>/` directory and its row in the root README table, commit `Remove <Name>`, and give the PR the body `<Name> is marked as killed in the [Cosmos chain registry](https://github.com/cosmos/chain-registry/blob/master/<project>/chain.json).` Removal PRs aren't part of an RC.
- **Docs:** after the release, branch `update-docs-vX.Y.Z`, run `bump-omnibus-version.sh` + `document.sh`, then open the PR `Update docs to vX.Y.Z [skip ci]`.

## CI
- `test.yml` builds and version-checks only the project dirs that changed on push and PR.
- `publish.yml` runs on `v*` tags or manual dispatch.
