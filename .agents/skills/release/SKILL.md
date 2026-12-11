---
name: release
description: Publish the final cosmos-omnibus release - squash-merge the update PRs, create the GitHub release (which tags master and publishes images), then bump all docs to the new omnibus version and open the "Update docs to vX [skip ci]" PR. Use for "final release", "publish the release", "release vX.Y.Z", "update docs".
argument-hint: [version]
---

# Final release

Remotes: `upstream` (akash-network/cosmos-omnibus) is the real repo, `origin` is the fork that branches are pushed to. See "Remotes" in `AGENTS.md`, including how to set `FORK_OWNER`.

Do this once the RC from `/release-candidate` has been tested. Confirm with the user before each outward-facing step (merging PRs, creating the release, pushing, opening/merging the docs PR).

## 1. Work out the version
- `git fetch upstream --tags`
- Use the argument if given. Otherwise it's the local `release-vX.Y.Z` branch that has no `vX.Y.Z` tag yet. Confirm that at least one `vX.Y.Z-rc*` tag exists; warn if not.
- The newest rc tag should point at the release branch's `HEAD` (`git tag --points-at release-vX.Y.Z`). If it doesn't, the branch has changed since the last RC and that code hasn't been published or tested. Warn the user and offer `/release-candidate` first.

## 2. Squash-merge the update PRs
- Update branches in the release: `git log --merges --format=%s upstream/master..release-vX.Y.Z`. Messages look like `Merge branch 'update-akash-v2.4.0' into release-…` or `Merge remote-tracking branch 'origin/update-akash-v2.4.0' into release-…`; ignore the `upstream/master` merges.
- For each, find its open PR: `gh pr list -R akash-network/cosmos-omnibus --head <branch> --state open --json number,title`. Check CI: `gh pr checks -R akash-network/cosmos-omnibus <number>`.
- Also list open chain-update PRs (titled `Update <Name> to <version>`) that are *not* in the release branch (see step 2 of `/release-candidate`). They weren't in any RC, so they aren't released now. Mention them so the user knows.
- Show the list and confirm, then merge them in the order they were merged into the release branch:
  `gh pr merge -R akash-network/cosmos-omnibus <number> --squash` (the repo only allows squash merges; the default squash title `Update X to vY (#N)` is what we want).
- Stop if any merge fails (e.g. conflict) and tell the user.

## 3. Create the GitHub release (confirm first)
This creates the `vX.Y.Z` tag on master, which triggers the publish workflow for the final images.
```bash
git fetch upstream
gh release create -R akash-network/cosmos-omnibus vX.Y.Z --target "$(git rev-parse upstream/master)" --title vX.Y.Z --generate-notes
```
Show the release URL. Notes are GitHub's auto-generated "What's Changed" list. Don't hand-write them unless asked. RC tags never get GitHub releases.

Start watching the publish run in the background (`gh run list -R akash-network/cosmos-omnibus --workflow publish.yml --limit 1`, then `gh run watch -R akash-network/cosmos-omnibus <id> --exit-status`) and report when it finishes. On failure, check the errors with `gh run view -R akash-network/cosmos-omnibus <id> --log-failed`.
- If the only failures are transient infrastructure errors, rerun just those jobs with `gh run rerun -R akash-network/cosmos-omnibus <id> --failed` and keep watching. These look like Docker Hub `failed to fetch oauth token`, `DeadlineExceeded`, or registry timeouts, usually in jobs for chains that weren't touched. Real build errors in a chain's own build steps should go to the user instead.

## 4. Docs branch
```bash
git switch -c update-docs-vX.Y.Z upstream/master
./bump-omnibus-version.sh vX.Y.Z
./document.sh
```
- `bump-omnibus-version.sh` updates `OMNIBUS_IMAGE` in `document.sh` and every `cosmos-omnibus:<old>-` image reference (root README, `_templates`, `_examples`, project docs). It fails if any old references remain.
- `document.sh` regenerates every project's `README.md`, `deploy.yml` and `docker-compose.yml` from `build.yml`, the Cosmos chain registry and the Polkachu API. It needs `yq`, `jq` and network access, and takes a few minutes, so run it in the background. Pass on its warnings (`Chain JSON not found`, `Chain is not live`, `Polkachu chain not found`) without trying to fix them in this PR.
  - `document.sh` waits out Polkachu rate limits (HTTP 429) itself, and fails loudly if the API returns something other than JSON. So `Polkachu chain not found` means Polkachu really returned `{"success":false}`: they have dropped that chain, and its Polkachu section is removed from the docs. To double-check, `curl -s https://polkachu.com/api/v2/chains/<id>` should return `Chain not found`, and the chain should be missing from `https://polkachu.com/api/v2/chains`.
  - For each chain reported as `Chain is not live (killed)`, offer to open a `Remove <Name>` PR after the release. See "Removing a chain" in `AGENTS.md`.
- Check `git diff --stat`. Normally the only change is the version (about 200 files, insertions equal deletions). Point out any content changes beyond the version so the user can eyeball them. Typical ones: chains whose Polkachu sections disappeared, and chains renamed in the registry (the `pretty_name` changes the README heading, e.g. XPLA → CONX).

## 5. Commit and PR (confirm first)
```bash
git commit -am "Update docs to vX.Y.Z [skip ci]"
git push -u origin update-docs-vX.Y.Z
gh pr create -R akash-network/cosmos-omnibus --base master --head "${FORK_OWNER}:$(git branch --show-current)" --title "Update docs to vX.Y.Z [skip ci]" --body ""
```
Ask whether to squash-merge it now (`gh pr merge -R akash-network/cosmos-omnibus <number> --squash`). `[skip ci]` means there are no checks to wait for.

## 6. Wrap up
Report the release URL, the docs PR URL and publish status. The local `release-vX.Y.Z` branch can be kept or deleted. Ask, don't delete by default.
