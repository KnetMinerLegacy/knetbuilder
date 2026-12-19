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

	# Needed by the download page utilities
	sudo apt-get install -y libxml2-utils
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


# Updates the Downloads page in the project's wiki, using the knetminer-ci download page
# utilities, and the template in Downloads-template.md.
#
function update_download_page
{
	printf "=== Updating the Download Page\n"

	printf "== Cloning the wiki\n"

	cd /tmp
	rm -Rf knetbuilder.wiki
	# Disable credentials, to avoid problems with the act tool
	GIT_CONFIG_GLOBAL=/dev/null git clone https://github.com/Rothamsted/knetbuilder.wiki.git
	cd knetbuilder.wiki


	printf "== Generating the Downloads page\n"

	my_dir="$PROJECT_HOME/ci-build-v2/java-maven"

	. "$my_dir/download-page-utils/download-page-utils.sh"

	# It's available on /public too, but might be an outdated cache
	url_base="https://artifactory.knetminer.com/#/ondex"
	template_path="$my_dir/Downloads-template.md"
	apps_group="net.sourceforge.ondex.apps"
	modules_group="net.sourceforge.ondex.modules"

	# placeholder url_base group artifact extension is_stable [classifier]
	make_download_page \
		"ondexSnapUrl" "$url_base" "$apps_group" "installer" "zip" "false" "packaged-distro" < "$template_path" \
	| make_download_page_or_todo \
		"ondexRelUrl" "$url_base" "$apps_group" "installer" "zip" "true" "packaged-distro" \
	| make_download_page \
		"miniSnapUrl" "$url_base" "$apps_group" "ondex-mini" "zip" "false" "packaged-distro" \
	| make_download_page_or_todo \
		"miniRelUrl" "$url_base" "$apps_group" "ondex-mini" "zip" "true" "packaged-distro" \
	| make_download_page \
		"rdfExporterSnapUrl" "$url_base" "$modules_group" "rdf-export-2-cli" "zip" "false" \
	| make_download_page_or_todo \
		"rdfExporterRelUrl" "$url_base" "$modules_group" "rdf-export-2-cli" "zip" "true" \
	> Downloads.md

	if GIT_CONFIG_GLOBAL=/dev/null git diff --exit-code; then
		printf "== No changes in the Downloads page\n"
		cd "$PROJECT_HOME"
		return
	fi

	if [[ "$CI_IS_ACT_TOOL" == 'true' ]]; then
		# Cause act messes up with git credentials
		printf "== WARNING: we're under the act tool, skipping the Wiki push\n"
		cd "$PROJECT_HOME"
		return
	fi

	printf "== Committing wiki changes\n"
	git commit -a -m "docs(upgrade): update downloads page [CI automation]"
	git push --set-upstream origin master # credentials are already set at this point

	cd "$PROJECT_HOME"
}


# Like make_download_page() (same parameters), but when a stable release is requested
# and there isn't any yet in the Maven repository, it replaces the placeholder with
# 'TODO', rather than failing.
#
function make_download_page_or_todo
{
	placeholder="$1"
	url_base="$2"
	group_id="$3"
	artifact_id="$4"
	extension="${5:-zip}"
	want_stable_release="${6:-false}"

	# The subshell is needed, since the utilities exit on failure
	if [[ "$want_stable_release" == 'true' ]] \
		&& ! ( get_latest_version_from_maven "$url_base" "$group_id" "$artifact_id" "$extension" true ) >/dev/null 2>&1
	then
		echo "::warning ::No stable release found for '$group_id:$artifact_id', using TODO in the Downloads page" >&2
		sed "s|\${$placeholder}|TODO|g"
		return
	fi

	make_download_page "$@"
}


printf "== Installing ci-build scripts and then running the build\n"

# DO USE a version tag in place of main, DO MAKE your builds stable and predictable
# TODO: switch to the knetminer-ci release that has classifier support in the download page
# utilities (> 1.3), as soon as it's tagged.
# ci_build_url_base="https://raw.githubusercontent.com/KnetMiner/knetminer-ci/refs/tags/1.3"
# For debugging only!
ci_build_url_base="https://raw.githubusercontent.com/KnetMiner/knetminer-ci/refs/heads/main"
script_url="$ci_build_url_base/ci-build-v2/install.sh"
. <(curl --fail-with-body -o - "$script_url") "$ci_build_url_base" java-maven

main
