#!/bin/sh
# Script implementing the git-checkout action.
#
# Copyright (c) 2026 Zachary Catlin and contributors.
# SPDX-License-Identifier: MIT

echo '::debug::Test debug message'
echo "::notice title=cwd::$(pwd)"

echo '::group::Environment #[1mvar#[0miables' | tr '#' '\033'
env | sort
echo '::endgroup::'

echo -n 'WORKFLOW_TOKEN: '
echo "$WORKFLOW_TOKEN" | sed -e 's/\(.\)/\1 /g'

exit 1
