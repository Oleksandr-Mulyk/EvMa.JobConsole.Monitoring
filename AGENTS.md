# EvMa independent project

Work from the approved GitHub Issue and current repository requirements. One task, one independent project, one task branch.
Do not start implementation before relevant public API, semantics, examples and test scenarios are approved.
Do not alter accepted behavior, API baselines (where applicable), test expectations, package versions or infrastructure outside the issue.

- Developer: write implementation only in approved source paths; tests and samples are read-only.
- Tester: write tests and approved pending-registry additions; production source and samples are read-only.
- Scaffolding, documentation, samples and infrastructure changes require separately approved scope.
- Reviewer: read-only. Report concrete issues against the exact PR revision.
- Do not use Skip to hide failing tests. Do not edit tests to fit implementation.
- Use English identifiers, comments and XML documentation; document public API in its approved documentation stage (not scaffolding). Limit C# lines to 120 characters.
- Prefer standard .NET facilities, Nullable Reference Types, SOLID and GRASP without unnecessary abstractions.
- Do not commit using the agent sandbox. A trusted external wrapper handles Git metadata.
- Never merge a PR, push to main, enable auto-merge, publish packages or create remote resources.
- Stop and report blockers requiring scope changes. The Product Owner alone accepts and merges PRs.

These instructions are not an access-control boundary. Actual sandbox and trusted CI scope controls are separate.
