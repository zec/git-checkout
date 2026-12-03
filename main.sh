#!/bin/sh
# Script implementing the git-checkout action.
#
# Copyright (c) 2026 Zachary Catlin and contributors.
# SPDX-License-Identifier: MIT

matches() {
    echo "$1" | egrep -q "$2" ;
}

if [ 'yes, indeed' = "$DEBUG_PRINT" ]
then
  echo '::group::Environment variables'
  env
  echo '::endgroup::'
fi

echo '::group::Git version installed'
git --version
echo '::endgroup::'

# Make CHECKOUT_DIR an absolute path if it isn't already:
if ! matches "$CHECKOUT_DIR" '^/'
then
  CHECKOUT_DIR="$(pwd)/${CHECKOUT_DIR}"
fi
# Remove trailing and multiple slashes:
CHECKOUT_DIR="$(echo "$CHECKOUT_DIR" | sed -e 's://*$::' -e 's:///*:/:g')"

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
  if [ '' = "$TOKEN" ]
  then
    TOKEN="$WORKFLOW_TOKEN"
  fi
fi

# Ensure checkout directory exists:
mkdir -p "$CHECKOUT_DIR"

# In other jobs or other job steps, we might be running as a different user.
# We want to make avoid "unsafe repository" errors when using Git as a different user:
git config --global --add safe.directory "$CHECKOUT_DIR"

# For this specific checkout, we want to set Git configuration temporarily:
GIT_CONFIG_GLOBAL="$(mktemp --tmpdir= gitconfig_XXXXXX)"
export GIT_CONFIG_GLOBAL

git config --global --add safe.directory "$CHECKOUT_DIR"

# Use $TOKEN as the authentication for all requests on this server:
git config set --global "http.${SERVER_URL}.extraHeader" "Authorization: Basic $(printf "x-access-token:%s" "$TOKEN" | base64 -w 0)"
# We're OK with the checkout being in a detached HEAD state:
git config set --global advice.detachedHead false

if [ 'yes, indeed' = "$DEBUG_PRINT" ]
then
  echo '::group::git configuration'
  cat "$GIT_CONFIG_GLOBAL"
  echo '::endgroup::'
fi

set +e

# Do the actual checkout:
printf '::group::Running \033[1mgit clone --depth=1 --revision=%s "%s" "%s"\033[0m\n' "$REV" "$REPO" "$CHECKOUT_DIR"
git clone --progress --depth=1 --revision="$REV" "$REPO" "$CHECKOUT_DIR" 2>&1
GIT_EXIT_CODE=$?
echo '::endgroup::'

# Clean up tempfiles:
rm -f "$GIT_CONFIG_GLOBAL"

if [ 0 = "$GIT_EXIT_CODE" ]
then
  printf '\033[1;92mCheckout successful.\033[0m\n'
else
  printf '\033[1;91mCheckout failed; `git clone` exited with code %d\033[0m\n' "$GIT_EXIT_CODE"
fi

exit "$GIT_EXIT_CODE"
