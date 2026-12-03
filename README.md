# Main iOS App Repository

## Disclaimer
This is not a full repository, only purposed for demonstration of Clean Architecture and the starting setups
Beta Testing here: [Testflight Here](https://testflight.apple.com/join/dyy841pX)

## Preview
<img width="3840" height="2160" alt="Slide 16_9 - 4" src="https://github.com/user-attachments/assets/88230e52-857b-4c86-b259-ca7af864d7d4" />


## Setup Tools & Framework
This project will use several tools that are expected to solve problems that arise in the future

But for the fast development purposed, we will **HALT** the mandatory use of this tools:

| Tool | Purpose in the project | Version listed in | Managed with |
| --- | --- | --- | --- |
| SwiftLint | Checks code conventions and automatically fixes some violations | `Mintfile` | Mint |
| SwiftFormat | Tidies code layout (indentation, wrapping, import order) | `Mintfile` | Mint |
| fastlane | Runs tests and manages signing via `match` | `Gemfile.lock` | RubyGems + Bundler |

Version numbers are intentionally not written in this README, so they never differ from the actual pin files.

For version pinning, the project uses the package managers Mint (Swift-based) and RubyGems (Ruby-based).

Setting up Swift-based packages:
```sh
brew install mint 

# Install the dependencies listed in the Mintfile
mint bootstrap
```

Setting up Ruby-based packages:
```sh
# rbenv is used to force Ruby to use the correct version
brew install rbenv 

# run this at the project root so it can read .ruby-version
rbenv install

# install the Gemfile dependencies
bundle install
```

## Provisioning Profile Setup 

When a consistent bundle ID is needed across developers, fastlane is a good tool for the job! The idea is to use one person's public key, private key, and certificate to create the provisioning profile, and to store all of it in a git repository encrypted with a passphrase.

### Pulling the Provisioning Profile

Just run
```sh
bundle exec fastlane match development --readonly
```

Follow the prompts you are given. It is important to use the bundle ID:
`dev.littledifferent.main.ios`. Then, in Xcode, you can leave "Automatically manage signing" unchecked and choose the option to use the match provisioning profile.


### Using Another Device

To run this project on a physical device, you need to notify the admin `danniel.ang8@gmail.com`, because the provisioning profile can only be edited by Danniel. 

Don't forget to provide the UDID of the device you want to register. Follow this guide to find it:
https://developer.apple.com/documentation/xcode/locating-device-identifiers

#### For admins: registering a new device

1. Register the device in the Apple Developer Portal, under Certificates, Identifiers & Profiles > Devices (name and UDID). Do not edit the provisioning profile manually in the portal, because the copy in the match repository does not change along with it.
2. Run without `--readonly`:
   ```sh
   bundle exec fastlane match development --force_for_new_devices
   ```
3. Make sure there is a new commit in the certificates repository. If there isn't, the device has not been picked up.
4. Ask the developer to run `match development --readonly` again to pull the latest profile.

If the device also needs to be included in an ad hoc build, repeat step 2 with `adhoc`.


## SwiftLint

SwiftLint checks code **conventions**, for example force unwrapping, function length, naming, and complexity. Most violations need a human decision; only some rules can be fixed automatically. Its goal in this project: to keep overly messy code out of the repository.

The version is pinned in the `Mintfile`:
```
realm/SwiftLint@<version>
```
Configuration lives in `.swiftlint.yml` at the project root.

To run please do the following:
```sh
# check only (the same command CI runs)
mint run swiftlint --strict

# fix violations that can be corrected automatically
mint run swiftlint --fix
```

`--fix` modifies your files. Commit or stash your work first, then review the changes with `git diff` before committing.

`--strict` treats warnings as errors, so CI fails if any violations remain.

### Excluding a single line

If a violation is intentional, disable the rule on that line only and write down the reason:
```swift
// swiftlint:disable:next force_unwrapping
// Reason: this value is guaranteed to exist because ...
let value = optionalValue!
```
Avoid disabling a rule for an entire file or project without discussing it with the team.

### Upgrading the version

1. Change the version in the `Mintfile`.
2. Run `mint bootstrap`.
3. Run lint and fix any new violations that appear.
4. Commit in a separate PR, not mixed with feature changes.

## SwiftFormat

SwiftFormat is a formatter: it reformats the **appearance** of code (indentation, line wrapping, spacing, import order) so it is uniform, which keeps PR diffs from being noisy because of style differences.

The version is pinned in the `Mintfile`:
```
nicklockwood/SwiftFormat@<version>
```
Configuration lives in `.swiftformat` at the project root.

To run please do the following:
```sh
# format the whole project (modifies files)
mint run swiftformat .

# check only, without modifying files (for CI)
mint run swiftformat . --lint
```

### Avoiding conflicting rules

Some SwiftLint and SwiftFormat rules handle the same thing (for example trailing commas and whitespace). If both are enabled with different styles, SwiftFormat writes one style and then SwiftLint complains about that style.

The rule: if something is already handled by SwiftFormat, disable the equivalent rule in `.swiftlint.yml`.

## Want to contributes?
[Read here first!](CONTRIBUTING.md)
