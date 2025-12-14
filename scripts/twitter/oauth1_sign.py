#!/usr/bin/env python3
"""
OAuth 1.0a signature generator for Twitter API.
Generates Authorization header for API requests.

Usage:
    python oauth1_sign.py METHOD URL PARAMS_JSON API_KEY API_SECRET ACCESS_TOKEN ACCESS_SECRET
"""

import sys
import time
import hmac
import hashlib
import base64
import urllib.parse
import secrets
import json


def percent_encode(s: str) -> str:
    """RFC 3986 percent encoding."""
    return urllib.parse.quote(s, safe='')


def generate_nonce() -> str:
    """Generate a random nonce."""
    return secrets.token_hex(16)


def generate_timestamp() -> str:
    """Generate current Unix timestamp."""
    return str(int(time.time()))


def create_signature_base_string(method: str, url: str, params: dict) -> str:
    """Create the signature base string."""
    # Sort and encode parameters
    sorted_params = sorted(params.items())
    param_string = '&'.join(f'{percent_encode(k)}={percent_encode(str(v))}' for k, v in sorted_params)

    # Create base string
    base_string = '&'.join([
        method.upper(),
        percent_encode(url),
        percent_encode(param_string)
    ])

    return base_string


def create_signature(base_string: str, consumer_secret: str, token_secret: str) -> str:
    """Create HMAC-SHA1 signature."""
    signing_key = f'{percent_encode(consumer_secret)}&{percent_encode(token_secret)}'

    hashed = hmac.new(
        signing_key.encode('utf-8'),
        base_string.encode('utf-8'),
        hashlib.sha1
    )

    return base64.b64encode(hashed.digest()).decode('utf-8')


def generate_oauth_header(
    method: str,
    url: str,
    query_params: dict,
    consumer_key: str,
    consumer_secret: str,
    access_token: str,
    access_token_secret: str
) -> str:
    """Generate complete OAuth Authorization header."""

    # OAuth parameters
    oauth_params = {
        'oauth_consumer_key': consumer_key,
        'oauth_nonce': generate_nonce(),
        'oauth_signature_method': 'HMAC-SHA1',
        'oauth_timestamp': generate_timestamp(),
        'oauth_token': access_token,
        'oauth_version': '1.0'
    }

    # Combine OAuth params with query params for signature
    all_params = {**oauth_params, **query_params}

    # Create signature
    base_string = create_signature_base_string(method, url, all_params)
    signature = create_signature(base_string, consumer_secret, access_token_secret)

    # Add signature to OAuth params
    oauth_params['oauth_signature'] = signature

    # Build Authorization header
    auth_header = 'OAuth ' + ', '.join(
        f'{percent_encode(k)}="{percent_encode(v)}"'
        for k, v in sorted(oauth_params.items())
    )

    return auth_header


if __name__ == '__main__':
    if len(sys.argv) != 8:
        print("Usage: oauth1_sign.py METHOD URL PARAMS_JSON API_KEY API_SECRET ACCESS_TOKEN ACCESS_SECRET", file=sys.stderr)
        sys.exit(1)

    method = sys.argv[1]
    url = sys.argv[2]
    params_json = sys.argv[3]
    api_key = sys.argv[4]
    api_secret = sys.argv[5]
    access_token = sys.argv[6]
    access_token_secret = sys.argv[7]

    try:
        params = json.loads(params_json)
    except json.JSONDecodeError:
        params = {}

    header = generate_oauth_header(
        method, url, params,
        api_key, api_secret,
        access_token, access_token_secret
    )

    print(header)
