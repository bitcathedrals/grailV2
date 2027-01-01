#! /usr/bin/env bash

GRAIL=$(dirname $(dirname $0))

cd ${GRAIL}/acp && npx claude-agent-acp

