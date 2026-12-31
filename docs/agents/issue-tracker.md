# Issue tracker

Track specs and tickets in [michaelbiggers/toddler-timer on GitHub](https://github.com/michaelbiggers/toddler-timer/issues). Run `gh` in this checkout. Verify the target with `gh repo view --json nameWithOwner` before filing the first issue in a session.

- Publish a spec as an issue. Use `gh issue create --title "..." --body-file <path>` for a multiline body.
- Read the ticket and its discussion with `gh issue view <number> --comments`.
- Link implementation tickets to their spec as GitHub sub-issues. If sub-issues are unavailable, add `Part of #<spec>` to each ticket and link the tickets in the spec.
- Record prerequisites as native GitHub blocking relationships. If unavailable, put `Blocked by: #<issue>` at the top of the dependent ticket. A ticket is ready to start when all its blockers are closed.

Use issues for requests and pull requests for delivery. Every change to `main` requires a PR. Follow the [merge workflow](../../AGENTS.md#changes-to-main) and link applicable issues in the PR.
