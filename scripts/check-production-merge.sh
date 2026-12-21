#!/usr/bin/env bash
set -euo pipefail

if [[ ${SOURCE_BRANCH:-} == kyron-play-test ]]; then
  echo "::error::Open a feature PR from main with the shared changes. The persistent test branch contains isolated client defaults."
  exit 1
fi

# Check the proposed production tree, including cherry-picked files.
set +e
git grep -Il -E 'pefbjatktmznwajqehtm|kyron-play-test-api(-[a-z0-9]+)?[.]onrender[.]com|android:label="Kyron Play Test"' HEAD -- app/lib app/android .github/workflows/flutter-release.yml
result=$?
set -e
case "$result" in
  0) echo "::error::Production client or release workflow contains isolated testing configuration."; exit 1 ;;
  1) ;;
  *) exit "$result" ;;
esac

# Checkout fetched the remote branches. Simulate bringing the proposed main
# into the current test branch without writing to either branch.
git merge-tree --write-tree refs/remotes/origin/kyron-play-test HEAD >/dev/null || {
  echo "::error::Cannot merge this proposed main into kyron-play-test cleanly. Update the test branch and rerun this check."
  exit 1
}
