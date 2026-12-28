#!/bin/bash
CUR_DIR=$(pwd)


echo "Start Jenkins..."
cd "$CUR_DIR/../../topics/helm/advanced/hands-on/deploy-jenkins/"
ls -la
./deploy.sh

# echo "Start ELK"
# cd "$CUR_DIR/../../topics/elk/basics/helloworld/installation/docker-compose"
# ls -la
# ./install.sh
