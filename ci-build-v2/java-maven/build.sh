#!/usr/bin/env bash
set -eE -o pipefail

# This is based on knetminer-ci (https://github.com/KnetMiner/knetminer-ci) and it's invoked by 
# the standard GH Action workflow, to bootstrap the CI build.
#
# It replaces the old hooks in ci-build/ (legacy knetminer-common framework):
#
# - build-before.sh -> stage_build_setup_local()
# - build-body.sh -> nothing, the default stage_build() does the same
# - build-end.sh -> stage_deploy_local()
#


# Maven and JVM options for the build. Installing Maven under the act tool is already
# done by the default stage_build_setup().
#
function stage_build_setup_local
{
	stage_build_setup

	export MAVEN_BUILD_ARGS="$MAVEN_BUILD_ARGS --no-transfer-progress"
	# DEBUG, deploys the top POM only, which is hugely faster and good to test the CI scripts.
	# uncomment when necessary
	# export MAVEN_BUILD_ARGS="$MAVEN_BUILD_ARGS -N"
	
	# Note: -Xms1G has problems with Neo4j 4.3
	export JAVA_TOOL_OPTIONS="-Xmx4G -Dsun.net.client.defaultConnectTimeout=600000 -Dsun.net.client.defaultReadTimeout=600000"
	# Let's make it less verbose
	export JAVA_TOOL_OPTIONS="$JAVA_TOOL_OPTIONS -Dorg.slf4j.simpleLogger.defaultLogLevel=INFO"
}


# Completes the deployment, after the basic 'mvn deploy'. 
#
# Here, updates the Downloads page.
#
function stage_deploy_local
{
	stage_deploy # Prints diagnostics
	is_deploy_mode || return 0

	update_download_page
}


# TODO: stub, to be migrated to the download page utilities in knetminer-ci 
# (ci-build-v2/java-maven/download-page-utils). The old implementation is in 
# ci-build/build-end.sh and ondex-knet-builder/src/main/deploy/mk_download_page.sh
#
function update_download_page
{
	printf "=== TODO: Updating the Download Page not migrated yet, skipping\n"
}


printf "== Installing ci-build scripts and then running the build\n"

# DO USE a version tag in place of main, DO MAKE your builds stable and predictable
ci_build_url_base="https://raw.githubusercontent.com/KnetMiner/knetminer-ci/refs/tags/1.3"
# For debugging only!
# ci_build_url_base="https://raw.githubusercontent.com/KnetMiner/knetminer-ci/refs/heads/main"
script_url="$ci_build_url_base/ci-build-v2/install.sh"
. <(curl --fail-with-body -o - "$script_url") "$ci_build_url_base" java-maven

main
