#!/bin/bash

set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends curl ca-certificates tini

curl -fsSL https://ngrok-agent.s3.amazonaws.com/ngrok.asc -o /usr/share/keyrings/ngrok.asc
echo "deb [signed-by=/usr/share/keyrings/ngrok.asc] https://ngrok-agent.s3.amazonaws.com bookworm main" \
    > /etc/apt/sources.list.d/ngrok.list

apt-get update
apt-get install -y ngrok

rm -rf /var/lib/apt/lists/*
