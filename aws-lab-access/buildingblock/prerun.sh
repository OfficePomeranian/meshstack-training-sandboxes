#!/usr/bin/env bash
# A StackSet adds the role to a new account a few minutes after the account exists.
# Wait for it here: the AWS provider fails right away when it cannot assume the role.
# Only AccessDenied means "not there yet". Any other error ends the wait without failing, so that
# OpenTofu reports it on apply and a destroy with an empty state still succeeds.
set -euo pipefail

command -v aws >/dev/null || nix profile add nixpkgs#awscli2

role_arn="arn:aws:iam::${TARGET_ACCOUNT_ID}:role/${TARGET_ROLE_NAME}"
deadline=$((SECONDS + 900))

while true; do
  if error=$(aws sts assume-role --role-arn "$role_arn" --role-session-name prerun-check --query 'Credentials.Expiration' --output text 2>&1 >/dev/null); then
    echo "Role $role_arn can be assumed."
    exit 0
  fi

  if [[ $error != *AccessDenied* ]]; then
    echo "Not waiting for $role_arn: $error" >&2
    exit 0
  fi

  if ((SECONDS >= deadline)); then
    echo "Role $role_arn still cannot be assumed after 15 minutes; continuing so OpenTofu reports the error." >&2
    exit 0
  fi

  echo "Waiting for $role_arn to become assumable..."
  sleep 20
done
