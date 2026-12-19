---
name: update-chain
description: Update a cosmos-omnibus chain/project to a new upstream version - finds the latest release, checks Go/binary requirements, runs update-project-version.sh, commits, opens the PR and waits for its CI to pass. Use for "update <chain>", "bump <chain> to vX", "new <chain> release".
argument-hint: <project> [version]
---

# Update a chain

Remotes: `upstream` (akash-network/cosmos-omnibus) is the real repo, `origin` is the fork that branches are pushed to. See "Remotes" in `AGENTS.md`, including how to set `FORK_OWNER`.

Arguments: `<project>` is the directory name (e.g. `akash`, `cosmoshub`). `[version]` is optional; if omitted, find the latest upstream release.

Confirm once: after steps 2–3, show the user the current → target version and the release-notes/build summary, and ask them to confirm. Once they confirm, carry out steps 4–8 (branch, update, commit, push, open the PR, wait for CI, push CI fixes to the update branch) without asking again. Still stop and ask if something unexpected comes up: the binary URL isn't found, the asset name changed in an unclear way, the diff isn't the expected size, or `update-project-version.sh` fails. Never merge the PR.

## 1. Preflight
- `git status --short` must be clean; if not, stop and tell the user.
- `git fetch upstream --tags`
- Read `<project>/build.yml` with `yq '.services.node.build.args' <project>/build.yml`: note `VERSION`, `REPOSITORY`, `BUILD_METHOD` (default `source`), `BINARY_URL`, `BUILD_PATH`, `GOLANG_VERSION` (default is the `ARG GOLANG_VERSION` in `Dockerfile`).

## 2. Find the target version
- Parse `owner/repo` from `REPOSITORY` (strip `.git`).
- If no version was given: `gh release list -R owner/repo --exclude-drafts --exclude-pre-releases --limit 5`. Fall back to `git ls-remote --tags --refs <REPOSITORY>` sorted by version if the project doesn't use GitHub releases. Ignore rc/beta/alpha tags.
- If the target equals the current `VERSION`, report "already up to date" and stop.
- Skim the release notes (`gh release view <tag> -R owner/repo`) and flag anything relevant to building/running: Go version changes, build changes, new binary asset names, required migrations or upgrade heights, and operator notes (e.g. `app.toml`/`config.toml` settings to change, snapshot restores). Summarise briefly for the user.

## 3. Check build requirements
- **Source builds:** fetch `go.mod` at the new tag (respect `BUILD_PATH` if set):
  `gh api "repos/owner/repo/contents/<BUILD_PATH>/go.mod?ref=<tag>" -H "Accept: application/vnd.github.raw"`
  Compare the `go` directive's major.minor with `GOLANG_VERSION`. The `go` directive is the minimum required version and is what decides this. The `toolchain` line is only upstream's preferred compiler: the official `golang` build image sets `GOTOOLCHAIN=local`, so it is not enforced. Mention it to the user if it's newer, but don't bump for it. If upstream needs newer Go, set `GOLANG_VERSION: "<major.minor>"` in `<project>/build.yml` (add the arg if it was relying on the Dockerfile default and the default is too old).
- **Binary builds:** compute the new `BINARY_URL` (old URL with the version swapped) and check it exists: `curl -sIL -o /dev/null -w '%{http_code}' <url>` should be `200`. If the asset name changed, find the right one from the release assets and update `BINARY_URL`/`BINARY_ZIP_PATH` by hand after the script runs.
- **Confirm with the user** (the only checkpoint): current → target version, any Go bump, and the release-note flags from step 2. After they confirm, run the rest of the skill through to the PR and CI without further prompts.

## 4. Branch and update
```bash
git switch -c update-<project>-<version> upstream/master
./update-project-version.sh <project> <old-version> <new-version>
```
The script updates the project's `build.yml`, `deploy.yml`, `docker-compose.yml`, `README.md` and the root README table. For `akash` it also updates the root README generic example, `_templates/*` and `_examples/**`. Then apply any manual edits from step 3.

Check `git diff --stat`: normally 5 files (16 for akash), plus any extras you made.

## 5. Optional local build
CI builds the changed project on the PR, so only do this if the user asks or the change is risky (new Go version, changed build method). It mirrors `.github/workflows/test.yml`:
```bash
cd <project> && docker buildx bake -f build.yml --allow fs.read=.. --set node.tags=<project> --set node.platform=linux/amd64 --load
docker run --platform=linux/amd64 --entrypoint='' <project> <PROJECT_BIN> version
```
Run it in the background; it can take a long time.

## 6. Commit
Title format is `Update <Name> to <version>`. Reuse the display name from history: `git log -1 --format=%s -- <project>/build.yml` (e.g. `CosmosHub`, `Akash`, `Tx` for coreum). Commit everything as one commit.

## 7. Push and PR
No further confirmation needed. The user already confirmed the version in step 3:
```bash
git push -u origin update-<project>-<version>
gh pr create -R akash-network/cosmos-omnibus --base master --head "${FORK_OWNER}:$(git branch --show-current)" --title "Update <Name> to <version>" --body ""
```
Do **not** merge the PR. PRs get squash-merged into master at final release time (see `/release`).

## 8. Wait for CI
`test.yml` builds and version-checks the changed project on the PR. Watch it in the background:
```bash
gh pr checks <pr-number> -R akash-network/cosmos-omnibus --watch --interval 30
```
The checks can take a few seconds to register after the PR opens. If `build (<project>)` fails, show the relevant error from `gh run view -R akash-network/cosmos-omnibus <run-id> --log-failed`, fix it on the update branch, commit and push again without asking, then tell the user what you changed.

Don't touch the release branch from this skill. `/release-candidate` picks up every open update PR whose CI has passed.

Finish by telling the user the PR URL and the CI result. The next step is either another `/update-chain`, or `/release-candidate` once all the chains for this release are ready.
