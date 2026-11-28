#!/bin/sh
# Script implementing the git-checkout action.
#
# Copyright (c) 2026 Zachary Catlin and contributors.
# SPDX-License-Identifier: MIT

echo '::group::Git version installed'
git --version
echo '::endgroup::'

echo '::group::Environment #[1mvar#[0miables' | tr '#' '\033'
env | sort
echo '::endgroup::'

exit 0
