# Continuous Integration Scripts for the Ondex KnetBuilder

Scripts in the hereby `ci-build-v2/` directory are used to manage both the CI builds and to make new releases. The scripts are based on the [KnetMiner CI][IN10] project (see its [ci-build-v2 documentation][IN15]), which is explained in [this presentation][IN20].

Scripts from the project are downloaded locally and launched by a dedicated [GitHub Action workflow][IN30].

This replaces the legacy [`../ci-build/`](../ci-build/) directory, which is deprecated.

[IN10]: https://github.com/KnetMiner/knetminer-ci
[IN15]: https://github.com/KnetMiner/knetminer-ci/blob/main/ci-build-v2/README.md
[IN20]: https://www.slideshare.net/mbrandizi/continuos-integration-knetminer
[IN30]: ../.github/workflows/build.yml


## Release variant

The same scripts can be used for releasing. As per the parent [KnetMiner CI][IN10] project, this can be done by [triggering the build workflow manually][RL10] (Using the 'Run Workflow' button) and passing a release version plus the version for the next Maven snapshot, for instance, `8.0` and `8.0.1-SNAPSHOT`. The applied policy is that the workflow first tags Maven and the git code with the release version, builds everything against that version and then changes the Maven POMs again to move them to the next snapshot/development version, with the idea that any new changes belong to the next release.

[RL10]: https://github.com/Rothamsted/knetbuilder/actions/workflows/build.yml


## Running the CI workflow with act

The [act tool][ACT10] is very useful for developing and troubleshooting GitHub Actions workflows. To run the build with it, you should pass it this environment:

```bash
act workflow_dispatch \
  --env CI_IS_ACT_TOOL=true \
  --env ACT_GIT_PASSWORD=<Your PAT> \
  --env CI_MAVEN_REPO_USER=<your user at artifactory.knetminer.com> \
  --env CI_MAVEN_REPO_PASSWORD=<your password at artifactory.knetminer.com> \
  --env TESTCONTAINERS_HOST_OVERRIDE=host.docker.internal
```

Explanations:
* `CI_IS_ACT_TOOL` CI build scripts make some necessary adaptations if they know they're under act (eg, they install Maven)
* `ACT_GIT_PASSWORD` act can't use github.GITHUB_TOKEN automatically, it needs this to be set manually
* `CI_MAVEN_REPO_*` the usual stuff
* `TESTCONTAINERS_HOST_OVERRIDE` docker-in-docker requires to fix the Docker network address, [details here](https://github.com/testcontainers/testcontainers-java/issues/4785)

[ACT10]: https://github.com/nektos/act
