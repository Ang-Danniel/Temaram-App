# AGENTS.md

Guidance for AI coding agents working in this repository.

## Read these first

- **`README.md`** — environment setup (Mint, rbenv + Bundler), SwiftLint,
  SwiftFormat, and fastlane `match` / provisioning.
  Read it before any tooling, CI, dependency, or code-signing work.
- **`CONTRIBUTING.md`** — branch naming and tags, commit messages, bug
  reports, and merge strategy per target branch.
  Read it before creating a branch, writing commits, or opening a PR.

These two files are the source of truth. Do not restate their setup steps
here, and never copy tool versions into this file — `Mintfile` and
`Gemfile.lock` own those.

## Everyday commands

Run the formatter before the linter, so SwiftLint checks code that is
already tidy.

```sh
mint run swiftformat .          # format (modifies files)
mint run swiftlint --fix        # auto-fixable violations
mint run swiftlint --strict     # check only — this is what CI runs

xcodebuild test \
  -project ios-main-app.xcodeproj \
  -scheme ios-main-app \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

First-time setup (`mint bootstrap`, `rbenv install`, `bundle install`) and
provisioning are in `README.md`.

## Conventions

- **Branches**: `<tag>/<detail>`, optionally `<tag>/<ticket>-<detail>`.
  Tags: `feat` `fix` `hotfix` `refactor` `test` `docs` `chore`.
  Lowercase, `-` separated; ticket keys stay as-is (`TECH-21`).
- **Base branch**: branch off `development`, except `hotfix` (off `main`).
- **Commits**: Conventional Commits, same tag vocabulary as branches.
- **Merging**: regular merge into `development` (squash if history is messy);
  merge commit for `development` → `main` and for hotfixes — never squash
  between long-lived branches.
- **SwiftLint exclusions**: per-line only (`// swiftlint:disable:next`) with a
  written reason. Don't disable a rule file- or project-wide without asking.
- **PRs**: fill in `.github/PULL_REQUEST_TEMPLATE.md`, including the
  **AI Disclosure** section.

## Project layout

Clean Architecture + MVVM, SwiftUI only. Read **`docs/ARCHITECTURE.md`**
before adding code: it defines each folder's purpose and the dependency rule
(Domain imports nothing from other layers).

- `ios-main-app/` — app sources, split into `App/`, `Presentation/`,
  `Domain/`, `Data/`, `Infrastructure/`, `Utilities/`, `Resources/`
- `ios-main-appTests/` — unit tests, mirroring the layers
- `docs/adr/` — Architecture Decision Records; add one for any architectural
  change
- `fastlane/` — `match` / signing
- `.github/workflows/ci.yml` — lint + unit test CI