# Loop Lab — retired CircleCI pipeline note

Status: **Superseded by Bitrise on 2026-12-10.**

The repository's iOS CI is now configured in [BITRISE-PIPELINE.md](BITRISE-PIPELINE.md) and the root [bitrise.yml](../../../bitrise.yml). The existing Bitrise app is connected to the GitHub repository and configured for the stable Xcode 27.2 macOS stack.

The old .circleci/config.yml was removed from the M02 branch to avoid maintaining two competing iOS CI definitions. Keep this file only as a historical record for the earlier CircleCI decision. Do not reactivate CircleCI unless the user explicitly changes the CI provider decision.
