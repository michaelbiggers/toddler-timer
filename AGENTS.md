## Changes to main

Every change to `main` must go through a GitHub pull request, including documentation, release fixes and small edits. Work on a separate branch, push that branch and open a PR targeting `main`. Never commit directly to `main`, push any ref to remote `main` or bypass the repository ruleset.

When asked to merge, merge through GitHub. If the PR is blocked, resolve the blocker or report it. After merging, update local `main` by fast-forwarding from `origin/main`.

## Agent skills

### Issue tracker

Track specs and implementation tickets in GitHub Issues. Use the [issue tracker guide](docs/agents/issue-tracker.md) when creating tickets or managing dependencies.

### Triage labels

When triaging an issue, apply the matching [triage label](docs/agents/triage-labels.md).

### Domain docs

Before specifying or implementing app behavior, consult the [domain docs guide](docs/agents/domain.md) for the design, shared vocabulary, and architectural decisions.

### App Store releases

Before preparing a release or responding to App Review, read the [release tagging rules and submission checklist](docs/app-review.md) on `main`. Check for required fixes before branching from a submitted tag.
