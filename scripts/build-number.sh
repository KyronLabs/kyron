#!/usr/bin/env bash
# Print the build number for the commit checked out: 1000000 plus how many
# commits it has.
#
# Every Android build carries versionCode 100000 + this number
# (app/android/app/build.gradle.kts), so a build from this script lands at
# versionCode 1100000 + the commit count -- and both of the places that
# number goes refuse to go backwards. A phone will not install a lower
# versionCode over a higher one, and Play will not accept an upload whose
# versionCode is not above every one uploaded before it.
#
# The 1000000 is the retired "Internal Play bundle" workflow's inheritance.
# It numbered the test bundles it handed to a person for a manual Play upload
# 1000000 + the count -- separate high version codes, so they would always
# install over anything else -- and one of them, versionCode 1101509, is still
# the highest code Play has ever accepted for this app. Releases numbered by
# the bare count ran into it: Release 0.1.54 was refused with "you cannot
# rollout this release because it does not allow any existing users to
# upgrade". Counting from 1000000 puts every build from either release line
# above everything Play has ever seen, and the count can grow for years
# before that runs out.
#
# It used to be each workflow's own run number. That was two counters: the
# development builds had reached 119 by the time Release ran for the first
# time, as run 1. Harmless while only releases made a bundle -- and a trap
# the moment anything else did. Upload one development bundle, 100119, and
# Play would have refused the next 118 releases as lower.
#
# A commit has more commits behind it than any of its ancestors, so the
# count only rises along a release line, whichever workflow does the
# counting. Both lines call this; a release is numbered from its tag's
# commit and the development builds after it from theirs. It also survives
# what a run number does not: a workflow renamed or recreated starts its run
# number at 1 again.
#
# What it does not survive is a release line's history being rewritten. Do
# not force-push main or kyron-play-test.
#
# Needs the full history. A shallow clone -- actions/checkout's default --
# has one commit, and would number every build 1.
set -euo pipefail

if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
  echo "This checkout is shallow, so it cannot count the commits behind HEAD." >&2
  echo "Check out with fetch-depth: 0." >&2
  exit 1
fi

count=$(git rev-list --count HEAD)

# The highest number published before the counter switched: development
# build 119. Only a rewritten history counts this low. The higher floor that
# matters in Play -- no build below 1001509 may upload, because versionCode
# 1101509 is already there -- is checked by the one job that uploads to
# Play, in .github/workflows/flutter-release.yml.
floor=119
if [ "$count" -le "$floor" ]; then
  echo "HEAD has $count commits, which is not above $floor -- the highest" >&2
  echo "build number published before the counter switched. Has history been" >&2
  echo "rewritten?" >&2
  exit 1
fi

echo "$((1000000 + count))"
