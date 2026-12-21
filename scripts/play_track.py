"""Choose the Play destination from the version tag's branch and client."""
import os
from pathlib import Path
import re
import subprocess


def select_track(tag, config, branches):
    if not re.fullmatch(r"refs/tags/v[0-9]+\.[0-9]+\.[0-9]+", tag):
        raise ValueError("Play submissions require a version tag")
    routes = {
        "main": ("https://kyron-47r6.onrender.com", "production"),
        "kyron-play-test": ("https://kyron-play-test-api-77rm.onrender.com", "internal"),
    }
    if len(branches) != 1 or branches[0] not in routes:
        raise ValueError("Ambiguous or unknown release branch")
    host, track = routes[branches[0]]
    defaults = re.findall(
        r"^\s*static const defaultApiOrigin =\s*'([^']+)';", config, re.M
    )
    if defaults != [host]:
        raise ValueError("Client API does not match the release branch")
    return track


if __name__ == "__main__":
    def git(*args):
        return subprocess.check_output(["git", *args], text=True).strip()

    ref = os.environ["GITHUB_REF"]
    commit = git("rev-parse", "HEAD")
    if git("rev-parse", ref + "^{commit}") != commit:
        raise SystemExit("The tag does not match the checked-out commit")
    branches = [
        branch for branch in ("main", "kyron-play-test")
        if commit in git("rev-list", "--first-parent", "origin/" + branch).splitlines()
    ]
    print(select_track(ref, Path("app/lib/config/supabase_config.dart").read_text(), branches))
