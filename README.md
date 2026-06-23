# git-alias-pack

A curated set of git aliases plus a pre-push guard that refuses force
pushes and deletions on shared branches. The aliases live in one include
file so they can be dropped onto any machine without touching the rest of
your global config.

## Quick start

    mkdir -p ~/.config/git
    cp gitconfig.aliases ~/.config/git/aliases.gitconfig
    git config --global include.path ~/.config/git/aliases.gitconfig
    install -m 0755 bin/git-guard-push .git/hooks/pre-push

Confirm the include took effect:

    git aliases | head -5
    git st

## Aliases

| Alias | Expands to | Notes |
| --- | --- | --- |
| `st` | `status -sb` | short status with branch header |
| `lg` | `log --graph --oneline --decorate -20` | recent history graph |
| `br` | `branch -vv` | branches with upstream tracking |
| `unstage` | `restore --staged` | drop files from the index |
| `amend` | `commit --amend --no-edit` | fold staged work into HEAD |
| `undo` | `reset --soft HEAD~1` | keep changes, drop the commit |
| `who` | `shortlog -sn --no-merges` | commit counts per author |
| `prune` | `fetch --prune` | drop stale remote refs |

## Guard behaviour

`bin/git-guard-push` runs as `pre-push` and reads the ref lines git sends
on stdin. A push that only fast-forwards, or that creates a new branch,
passes without comment.

| Setting | Default | Meaning |
| --- | --- | --- |
| `GIT_GUARD_PROTECTED` | `main master release/*` | patterns that may not be rewritten |
| `ALLOW_FORCE_PUSH` | `0` | set to `1` for one deliberate rewrite |
| exit `0` | - | fast-forward, new branch, or allowed rewrite |
| exit `1` | - | push would rewrite or delete a protected branch |
| exit `2` | - | no ref lines on stdin, usage printed |

## Sample session

    $ git push --force origin main
    git-guard-push: refusing force push to protected branch main
    git-guard-push: set ALLOW_FORCE_PUSH=1 for a deliberate rewrite
    error: failed to push some refs to 'origin'

    $ ALLOW_FORCE_PUSH=1 git push --force origin main
    git-guard-push: rewrite of main allowed by ALLOW_FORCE_PUSH=1

## Tests

    ./tests/run-tests.sh

The suite checks script syntax, parses `config/aliases.json`, counts the
alias entries, and feeds synthetic ref lines to the guard for the delete
and new-branch paths.
