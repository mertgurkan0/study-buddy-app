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

### ios build

```sh
[bundle exec] fastlane ios build
```

Build the App Store IPA with Flutter

### ios status

```sh
[bundle exec] fastlane ios status
```

Print what App Store Connect currently holds for this app

### ios check

```sh
[bundle exec] fastlane ios check
```

Validate metadata against App Store rules without uploading anything

### ios verify_binary

```sh
[bundle exec] fastlane ios verify_binary
```

Validate the built binary before uploading it

### ios clear_screenshots

```sh
[bundle exec] fastlane ios clear_screenshots
```

Delete every screenshot on the listing. Run before `metadata` to clear duplicates.

### ios metadata

```sh
[bundle exec] fastlane ios metadata
```

Upload metadata and screenshots only. Does not touch the binary.

### ios beta

```sh
[bundle exec] fastlane ios beta
```

Upload the build to TestFlight for internal testing

### ios release

```sh
[bundle exec] fastlane ios release
```

Upload binary, metadata and screenshots, then submit for App Store review

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
