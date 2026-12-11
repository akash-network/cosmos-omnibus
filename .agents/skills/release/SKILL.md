---
name: release
description: Manage the cosmos-omnibus local release branch and release candidates - create/reuse the release branch, merge CI-passing update branches into it, and optionally tag vX.Y.Z-rcN and push the tag to trigger the publish workflow. Use for "merge <update branch> into the release", "cut an rc", "new release candidate", "tag rc".
argument-hint: [update-branch ...] [rcN]
---

# Release branch and release candidates

This skill does two separate things: merging update branches into the local release branch (steps 1-2), and cutting an RC (steps 3-4). If the user only asked to merge branches, stop after step 2 and offer to cut an RC. If they asked for an RC (e.g. `/release rc2`), do every step and treat the request as confirmation for step 3.

Remotes: `upstream` (akash-network/cosmos-omnibus) is the real repo, `origin` is the fork that branches are pushed to. See "Remotes" in `AGENTS.md`, including how to set `FORK_OWNER`.

Release branches (`release-vX.Y.Z`) are **local only — never push them**. Only tags are pushed. Pushing a `v*` tag triggers `.github/workflows/publish.yml`, which builds and pushes **every** project image as `ghcr.io/akash-network/cosmos-omnibus:<tag>-<project>-<version>` (about 20 minutes).

Tags are lightweight (`git tag <name>`, not `-a`).

## 1. Work out the version
- `git fetch upstream --tags`
- Latest final release: `git tag -l 'v*' --sort=-v:refname | grep -v -- '-rc' | head -1`. The next version bumps the patch (e.g. `v1.2.50` → `v1.2.51`) unless the user says otherwise.
- If local `release-<next>` exists, reuse it. Otherwise create it: `git switch -c release-<next> upstream/master`.
- If `upstream/master` has moved since the branch was created (e.g. a docs PR merged), it's fine to `git merge upstream/master` into it.

## 2. Merge update branches
- If branch names were given as arguments, use them. Otherwise list candidates: local `update-*` branches not yet merged into the release branch (`git branch --no-merged release-<next> --list 'update-*'`), excluding `update-docs-*` and branches whose PR is already merged/closed (`gh pr list -R akash-network/cosmos-omnibus --state all --head <branch>`). Ask the user which to include.
  - The `--no-merged` list is noisy. Old update branches were squash-merged into master, so git never sees them as merged and they stay in the list forever. The PR-state filter is what weeds them out. An older version of a chain whose newer update is already in the release branch can be ignored too.
- Only merge branches whose PR CI has passed (`gh pr checks <pr> -R akash-network/cosmos-omnibus`). If it's still running or failing, tell the user and leave that branch out.
- `git merge --no-ff <branch>` for each (keep git's default message).

## 3. Tag and push (confirm first)
- Next RC number: count existing `git tag -l '<next>-rc*'` and add 1.
- Unless the user already asked for this RC, show them: the tag name, the chains included (`git log --oneline upstream/master..release-<next> --no-merges`), and that pushing will publish images.
- Then:
```bash
git tag <next>-rcN
git push upstream <next>-rcN
```

## 4. Follow the publish run
- `gh run list -R akash-network/cosmos-omnibus --workflow publish.yml --limit 1` to get the run ID, then watch it in the background (`gh run watch -R akash-network/cosmos-omnibus <id> --exit-status`).
- When it finishes, report success/failure. On failure, show the failed jobs (`gh run view -R akash-network/cosmos-omnibus <id> --log-failed`, trimmed to the relevant error).
- List the RC images for the updated chains so the user can test them, e.g. `ghcr.io/akash-network/cosmos-omnibus:v1.2.51-rc1-akash-v2.4.0` (version comes from each project's `build.yml`).

When testing is done, the next step is `/update-docs` to publish the final release.
