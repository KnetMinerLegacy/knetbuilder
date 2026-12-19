mvn_repo_opts="-DrepositoryId=knetminer-ondex
	-Durl=https://artifactory.knetminer.com/ondex"

mvn deploy:deploy-file $mvn_repo_opts \
	-DgroupId=org.clapper.util \
	-DartifactId=ocutil \
	-Dversion=2.5.1 \
	-Dpackaging=jar \
  -Dfile=ocutil-2.5.1.jar

