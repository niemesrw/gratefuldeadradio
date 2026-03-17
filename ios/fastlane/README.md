fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## iOS

### ios api_key

```sh
[bundle exec] fastlane ios api_key
```

Create API key connection

### ios screenshots

```sh
[bundle exec] fastlane ios screenshots
```

Upload screenshots only

### ios metadata

```sh
[bundle exec] fastlane ios metadata
```

Upload metadata only (run after preparing submission in ASC)

### ios submit

```sh
[bundle exec] fastlane ios submit
```

Submit the app for review

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
