#! /usr/bin/env bash
set -e

ROOT=$($SCRIPTS_DIR/repository_root.py)
REPO_NAME=$(basename $ROOT)

echo "REPO_NAME: $REPO_NAME"
echo "ROOT: $ROOT"

if [ "$ROOT" == "$HOME" ] ; then
    echo "Root not found"
    exit 1
fi

cd $ROOT
PROJECT_DIR=$HOME/projects/$REPO_NAME
mkdir -p $PROJECT_DIR
./ya ide vscode-clangd -P $PROJECT_DIR -W $PROJECT --use-arcadia-root --setup-tidy ydb
