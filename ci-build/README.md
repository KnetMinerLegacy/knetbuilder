# DEPRECATED: Legacy Continuous Integration Scripts

**This directory is deprecated**. The scripts here are hooks for the legacy CI framework in
[knetminer-common][10] and are no longer used by the build workflow.

They have been replaced by [`../ci-build-v2/`](../ci-build-v2/), which is based on the
[KnetMiner CI][20] project (see its [ci-build-v2 documentation][30]).

This directory is kept only until the migration to the new framework is completed and tested, after
which it will be removed. Likewise, the old workflow is kept in
[`../.github/workflows/build.yml.old`](../.github/workflows/build.yml.old).

[10]: https://github.com/KnetMinerLegacy/knetminer-common/blob/master/README.md#continuous-integration-support-files
[20]: https://github.com/KnetMiner/knetminer-ci/
[30]: https://github.com/KnetMiner/knetminer-ci/blob/main/ci-build-v2/README.md
