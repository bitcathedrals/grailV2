#! /usr/bin/env bash

SCRIPTS=$(dirname $0)
GRAIL=$(dirname $SCRIPTS)

echo "$GRAIL"

test -d acp || mkdir acp
cd acp
npm install @agentclientprotocol/claude-agent-acp
npm install @anthropic-ai/claude-agent-sdk
