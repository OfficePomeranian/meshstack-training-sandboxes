#!/usr/bin/env bash
# A StackSet adds the role to a new account a few minutes after the account exists.
# Wait for it here: the AWS provider fails right away when it cannot assume the role.
set -euo pipefail

command -v aws >/dev/null || nix profile add nixpkgs#awscli2

role_arn="arn:aws:iam::${TARGET_ACCOUNT_ID}:role/${TARGET_ROLE_NAME}"
deadline=$((SECONDS + 900))

until aws sts assume-role --role-arn "$role_arn" --role-session-name prerun-check --query 'Credentials.Expiration' --output text >/dev/null 2>&1; do
  if ((SECONDS >= deadline)); then
    echo "Role $role_arn still cannot be assumed after 15 minutes; continuing so OpenTofu reports the error." >&2
    exit 0
  fi
  echo "Waiting for $role_arn to become assumable..."
  sleep 20
done

echo "Role $role_arn can be assumed."
