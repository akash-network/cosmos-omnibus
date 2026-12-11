---
name: release-candidate
description: Prepare a cosmos-omnibus release candidate - continue or start the local release branch, merge the open update PRs into it, tag and push vX.Y.Z-rcN to trigger the publish workflow, then add the pre-release image to each PR description. Use for "cut an rc", "release candidate", "tag rc", "rc2".
argument-hint: [rcN | vX.Y.Z]
---

# Prepare a release candidate

Remotes: `upstream` (akash-network/cosmos-omnibus) is the real repo, `origin` is the fork that branches are pushed to. See "Remotes" in `AGENTS.md`, including how to set `FORK_OWNER`.

Release branches (`release-vX.Y.Z`) are **local only — never push them**. Only tags are pushed. Pushing a `v*` tag triggers `.github/workflows/publish.yml`, which builds and pushes **every** project image as `ghcr.io/akash-network/cosmos-omnibus:<tag>-<project>-<version>` (about 20 minutes).

Tags are lightweight (`git tag <name>`, not `-a`).

## 1. Release branch
- `git status --short` must be clean; if not, stop and tell the user.
- `git fetch upstream --tags`
- The current release branch is the highest local `release-vX.Y.Z` that has no `vX.Y.Z` tag yet. If there is one, continue it (`git switch release-vX.Y.Z`).
- Otherwise start a new one. The latest final release is `git tag -l 'v*' --sort=-v:refname | grep -v -- '-rc' | head -1`. Bump the patch (e.g. `v1.2.50` → `v1.2.51`) unless the user gave a version, then `git switch -c release-<next> upstream/master`.
- If `upstream/master` has moved since the branch was created (`git merge-base --is-ancestor upstream/master HEAD` fails), `git merge --no-edit upstream/master`.

## 2. Find the PRs to include
Use open PRs, not local branches. Old local `update-*` branches were squash-merged into master, so git never sees them as merged.
```bash
gh pr list -R akash-network/cosmos-omnibus --state open --json number,title,headRefName,headRepositoryOwner \
  --jq ".[] | select(.headRepositoryOwner.login == \"${FORK_OWNER}\" and (.title | test(\"^Update .+ to \")) and (.title | startswith(\"Update docs\") | not))"
```
Chain-update PRs are titled `Update <Name> to <version>`. Filter on the title, not the branch name: other branches can start with `update-` too (e.g. a skills change).
- Check each PR's CI: `gh pr checks <number> -R akash-network/cosmos-omnibus`. Include only PRs whose checks have passed. List any that are pending or failing and leave them out.
- Any other open PR that isn't a chain update (e.g. skills/docs changes, `Remove <Name>` PRs) is not part of the RC. Ignore it unless the user asks.

## 3. Merge
For each PR branch, in PR-number order:
```bash
git fetch origin <branch>
git merge --no-ff --no-edit origin/<branch>
```
Merging from `origin` works without a local branch and picks up fixes pushed since the last RC. A branch that's already in with nothing new just reports "Already up to date". Keep git's default merge message. On a conflict, `git merge --abort` and tell the user.

## 4. Tag and push (confirm first)
- Next RC number: count existing `git tag -l '<next>-rc*'` and add 1.
- If the release branch is unchanged since the last RC (the newest rc tag already points at `HEAD`), say so and ask whether another RC is really wanted.
- Show the user:
  - the tag name
  - the chains included (`git log --oneline upstream/master..HEAD --no-merges`)
  - that pushing will publish every image
  - the PR descriptions that will be updated once publish succeeds
- If the user already asked for this RC (e.g. `/release-candidate rc2`), treat that as confirmation. Otherwise wait for it, then:
```bash
git tag <next>-rcN
git push upstream <next>-rcN
```

## 5. Follow the publish run
- `gh run list -R akash-network/cosmos-omnibus --workflow publish.yml --limit 1` to get the run ID (wait a few seconds after pushing), then watch it in the background (`gh run watch -R akash-network/cosmos-omnibus <id> --exit-status`).
- On failure, show the failed jobs (`gh run view -R akash-network/cosmos-omnibus <id> --log-failed`, trimmed to the relevant error) and stop. Don't touch the PR descriptions.
- If the only failures are transient infrastructure errors, rerun just those jobs with `gh run rerun -R akash-network/cosmos-omnibus <id> --failed` and keep watching. These look like Docker Hub `failed to fetch oauth token`, `DeadlineExceeded`, or registry timeouts, usually in jobs for chains that weren't touched. Real build errors in a chain's own build steps should go to the user instead.

## 6. Update PR descriptions
After publish succeeds, update every chain-update PR in the release branch, not just the ones merged this time. The image is
`ghcr.io/akash-network/cosmos-omnibus:<tag>-<project>-<version>`, where `<project>` is the directory changed by the PR and `<version>` is `VERSION` in that project's `build.yml` on the release branch.

Read the body (`gh pr view <number> -R akash-network/cosmos-omnibus --json body --jq .body`), then:
- If it has a `Pre-release image:` line, replace it with the new image so it points at the newest RC.
- Otherwise add the line. On an empty body, it becomes the whole body.
- Leave the rest of the body untouched.

The line format is:
```
Pre-release image: `ghcr.io/akash-network/cosmos-omnibus:v1.2.51-rc2-osmosis-v32.0.4`
```
Write it back with `gh pr edit <number> -R akash-network/cosmos-omnibus --body-file <file>`.

## 7. Report
Give the publish result, the RC images and the PRs updated. Once the RC has been tested, the next step is `/release` to publish the final release.
