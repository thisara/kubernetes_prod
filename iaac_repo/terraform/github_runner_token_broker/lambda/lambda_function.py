import os
import json
import time

import boto3
import jwt
import requests


secrets_client = boto3.client("secretsmanager")

GITHUB_API = "https://api.github.com"

SECRET_ARN = os.environ["GITHUB_SECRET_ARN"]
GITHUB_OWNER = os.environ["GITHUB_OWNER"]
GITHUB_REPO = os.environ["GITHUB_REPO"]


def get_github_app_credentials():

    response = secrets_client.get_secret_value(
        SecretId=SECRET_ARN
    )

    return json.loads(response["SecretString"])


def generate_jwt(app_id, private_key):

    now = int(time.time())

    payload = {
        "iat": now - 60,
        "exp": now + 540,
        "iss": str(app_id)
    }

    return jwt.encode(
        payload,
        private_key,
        algorithm="RS256"
    )


def github_headers(token):

    return {
        "Authorization": f"Bearer {token}",
        "Accept": "application/vnd.github+json"
    }


def get_installation_token(app_jwt, installation_id):

    url = (
        f"{GITHUB_API}/app/installations/"
        f"{installation_id}/access_tokens"
    )

    response = requests.post(
        url,
        headers=github_headers(app_jwt),
        json={
            "repositories": [GITHUB_REPO],
            "permissions": {
                "administration": "write"
            }
        },
        timeout=10
    )

    response.raise_for_status()

    return response.json()["token"]


def get_runner_token(installation_token):

    url = (
        f"{GITHUB_API}/repos/"
        f"{GITHUB_OWNER}/{GITHUB_REPO}"
        "/actions/runners/registration-token"
    )

    response = requests.post(
        url,
        headers=github_headers(installation_token),
        timeout=10
    )

    response.raise_for_status()

    return response.json()


def lambda_handler(event, context):

    credentials = get_github_app_credentials()

    app_jwt = generate_jwt(
        credentials["app_id"],
        credentials["private_key"]
    )

    installation_token = get_installation_token(
        app_jwt,
        credentials["installation_id"]
    )

    runner = get_runner_token(
        installation_token
    )

    return {
        "token": runner["token"],
        "expires_at": runner["expires_at"]
    }