#!/bin/sh
# Script implementing the git-checkout action.
#
# Copyright (c) 2026 Zachary Catlin and contributors.
# SPDX-License-Identifier: MIT

set +e

matches() {
    echo "$1" | egrep -q "$2" ;
}

# Make CHECKOUT_DIR an absolute path if it isn't already:
if ! matches "$CHECKOUT_DIR" '^/'
then
  CHECKOUT_DIR="$(pwd)/${CHECKOUT_DIR}"
fi
# Remove trailing slashes:
CHECKOUT_DIR="$(echo "$CHECKOUT_DIR" | sed -e 's:\(//*\)$::')"

# Handle things specially if $REPO is in user/repository form:
if matches "$REPO" '^[^/:]+/[^/:]+$'
then
  if matches "$SERVER_URL" '/$'
  then
    REPO="${SERVER_URL}${REPO}"
  else
    REPO="${SERVER_URL}/${REPO}"
  fi

  if ! matches "$REPO" '\.git$'
  then
    REPO="${REPO}.git"
  fi

  # Default to the workflow token:
  if test '' == "$TOKEN"
  then
    TOKEN="$WORKFLOW_TOKEN"
  fi
fi

echo '::group::Git version installed'
git --version
echo '::endgroup::'

echo '::group::Environment variables'
env | sort
echo '::endgroup::'

# Ensure checkout directory exists:
mkdir -p "$CHECKOUT_DIR"

# In other jobs or other job steps, we might be running as a different user.
# We want to make avoid "unsafe repository" errors when using Git as a different user:
git config --global --add safe.directory "$CHECKOUT_DIR"

# For this specific checkout, we want to set Git configuration temporarily:
GIT_CONFIG_GLOBAL="$(mktemp --tmpdir= gitconfigXXXXXX)"
export GIT_CONFIG_GLOBAL

git config --global --add safe.directory "$CHECKOUT_DIR"

# Use $TOKEN as the authentication for all requests on this server:
git config set --global --url="$SERVER_URL" http.extraHeader "Authorization: Bearer ${TOKEN}"

echo '::group::$GIT_CONFIG_GLOBAL contents'
cat "$GIT_CONFIG_GLOBAL"
echo '::endgroup::'

rm -f "$GIT_CONFIG_GLOBAL"
exit 0
