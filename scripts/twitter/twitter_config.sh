#!/bin/bash
# Twitter API Configuration
# Loads credentials from environment

# Load from .env file
ENV_FILE="/home/developer/.env"
if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
fi

# Export for use by other scripts
export TWITTER_BEARER_TOKEN="${TWITTER_BEARER_TOKEN}"
export TWITTER_API_KEY="${TWITTER_API_KEY}"
export TWITTER_API_SECRET_KEY="${TWITTER_API_SECRET_KEY}"
export TWITTER_ACCESS_TOKEN="${TWITTER_ACCESS_TOKEN}"
export TWITTER_ACCESS_TOKEN_SECRET="${TWITTER_ACCESS_TOKEN_SECRET}"

# Validate credentials
if [ -z "$TWITTER_BEARER_TOKEN" ] && [ -z "$TWITTER_API_KEY" ]; then
    echo "Error: No Twitter credentials found in .env" >&2
    exit 1
fi
