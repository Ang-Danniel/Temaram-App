# Contributing Guidelines

This document contains guidelines for contributing to this project.
Please read it before you start participating.

**Topics**

* [Branch Naming](#branch-naming)
* [Commit Messages](#commit-messages)
* [Reporting Bugs](#reporting-bugs)
* [Merging](#merging)

## Branch Naming

Permanent branches:

- `main`: the release branch. It always matches the version released to the App Store.
- `development`: the integration branch for ongoing development.

All other work is done in separate branches, which are deleted after they are merged.

### Format

`<tag>/<detail>`

A ticket key or issue number may be added before the detail:
`<tag>/<ticket>-<detail>` or `<tag>/<issue>-<detail>`.

Focus on readability, no need to be too strict!

Examples:

- `feat/TECH-21-setup-swiftlint`
- `fix/ISSUE-19-login-crash`
- `fix/TECH-21-ISSUE-19-login-crash`
- `hotfix/app-intent-schema-not-working`
- `docs/update-readme`

### Tags

| Tag        | Used for                                                                      |
| ---------- | ----------------------------------------------------------------------------- |
| `feat`     | New feature                                                                   |
| `fix`      | Bug fix                                                                       |
| `hotfix`   | Urgent fix for an already released version (branched from `main`)             |
| `refactor` | Restructuring code without changing behavior                                  |
| `test`     | Adding or improving tests                                                     |
| `docs`     | Documentation                                                                 |
| `chore`    | Routine work (dependencies, configuration, tooling)                           |

If a task doesn't fit any tag, pick the closest one (usually `chore`).

### Writing guidelines

- Use lowercase, with words separated by `-`. Ticket keys and issue numbers are
  written as-is (`TECH-21`, `ISSUE-19`).
- Avoid spaces and special characters (including the apostrophe `'`), because they
  cause trouble in the terminal and in scripts.
- Keep it short and clear. One branch per purpose.
- A ticket key or issue number is optional, but recommended for easier tracking.


## Commit Messages

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/),
reusing the same tags as branch names (see the table above).

### Format

`<tag>(<scope>): <subject>`

The scope is optional. Add it when it makes the change easier to scan.

Examples:

- `feat(login): add sign-in with apple`
- `ci(cache-mint): adding cache in workflows`
- `build: add unit test target and SwiftLint build phase`
- `docs: update readme`

### Writing guidelines

- Keep the subject short and lowercase, with no period at the end.
- Describe what the commit does, not how you did it.
- A body is optional. Add one when the subject cannot carry the "why",
  separated from the subject by a blank line.


## Reporting Bugs

Issues are used only for bug reports. Please follow the provided template.