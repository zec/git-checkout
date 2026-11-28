#!/bin/sh
# Script implementing the git-checkout action.
#
# Copyright (c) 2026 Zachary Catlin and contributors.
# SPDX-License-Identifier: MIT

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
  if [ '' == "$TOKEN" ]
  then
    TOKEN="$WORKFLOW_TOKEN"
  fi
fi

echo "#[1;92m${CHECKOUT_DIR}#[0m #[1;91m${REPO}#[0m" | tr '#' '\033'

# Ensure checkout directory exists:
mkdir -p "$CHECKOUT_DIR"

mount

echo '::group::Git version installed'
git --version
echo '::endgroup::'

echo '::group::Environment variables'
env | sort
echo '::endgroup::'

exit 0
