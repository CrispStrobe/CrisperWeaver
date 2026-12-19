#!/usr/bin/env python3
"""Guard and publish changed-only rolling CrisperWeaver nightlies.

Only the `nightly` release/tag is replaced. A private draft stages the current
run's verified assets before the old release is removed. No platform's stale
assets are carried over, and incomplete uploads never mark a commit published.
"""

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import subprocess
import sys
import uuid
from dataclasses import dataclass
from pathlib import Path


NIGHTLY = "nightly"
SHA_RE = re.compile(r"[0-9a-f]{40}")
RELEASE_MARKER = "<!-- nightly-build-sha: {} -->"
ANDROID_CERT_SHA256 = "f810e2ca1033655e406a82e3baec2923cf8bdc73d2c5c38bcb8344a46f44a5d9"
PLATFORMS = {
    "macos": "crisper_weaver-macos.zip",
    "linux": "crisper_weaver-linux-x64.tar.gz",
    "windows": "crisper_weaver-windows-x64.zip",
    "android": "crisper_weaver-android-arm64.apk",
    "ios": "crisper_weaver-ios-unsigned.ipa",
}
WINDOWS_MSIX = "crisper_weaver-windows-x64.msix"
ANDROID_CERT = "crisper_weaver-android-signing-cert.sha256.txt"


class NightlyError(RuntimeError):
    pass


def run(*args, check=True, input_text=None):
    result = subprocess.run(
        args, text=True, capture_output=True, input=input_text, check=False
    )
    if check and result.returncode:
        raise NightlyError(f"{args[0]} {args[1]} failed: {result.stderr.strip()}")
    return result


def validate_sha(sha):
    if not SHA_RE.fullmatch(sha):
        raise NightlyError("Expected an exact 40-character lowercase commit SHA")
    return sha


def verify_checkout(sha):
    actual = run("git", "rev-parse", "HEAD").stdout.strip()
    if actual != sha:
        raise NightlyError(f"Checkout {actual} does not match scheduled source {sha}")


def gh_api(endpoint, *, method="GET", data=None, allow_missing=False):
    args = ["gh", "api", "--include", "--method", method, endpoint]
    if data is not None:
        args.extend(["--input", "-"])
    result = run(*args, check=False, input_text=json.dumps(data) if data is not None else None)
    headers, _, body = result.stdout.partition("\n\n")
    match = re.match(r"HTTP/\S+ (\d{3})(?:\s|$)", headers)
    status = int(match.group(1)) if match else None
    if allow_missing and status == 404:
        return None
    if result.returncode or status is None or not 200 <= status < 300:
        raise NightlyError(f"GitHub API {method} {endpoint} failed (HTTP {status}): {result.stderr.strip()}")
    if status == 204:
        return None
    try:
        return json.loads(body)
    except json.JSONDecodeError as exc:
        raise NightlyError(f"GitHub API returned invalid JSON for {endpoint}") from exc


@dataclass(frozen=True)
class TagState:
    # The unpeeled object id is required for a compare-and-swap git push.
    oid: str
    commit: str


def tag_state(tag=NIGHTLY):
    ref = f"refs/tags/{tag}"
    result = run("git", "ls-remote", "--tags", "origin", ref, ref + "^{}")
    refs = {}
    for line in result.stdout.splitlines():
        sha, name = line.split("\t", 1)
        refs[name] = validate_sha(sha)
    if ref not in refs:
        return None
    return TagState(refs[ref], refs.get(ref + "^{}", refs[ref]))


def release_path(repository, release_id):
    return f"repos/{repository}/releases/{release_id}"


def nightly_release(repository):
    release = gh_api(f"repos/{repository}/releases/tags/{NIGHTLY}", allow_missing=True)
    if release is not None:
        if release.get("tag_name") != NIGHTLY:
            raise NightlyError("Unexpected release tag in GitHub API response")
        if release.get("prerelease") is not True:
            raise NightlyError("Refusing to overwrite an existing non-prerelease named nightly")
    return release


def should_build(sha, tag, release):
    return not (
        tag is not None
        and tag.commit == sha
        and release is not None
        and release.get("draft") is False
        and release.get("prerelease") is True
        and RELEASE_MARKER.format(sha) in (release.get("body") or "")
    )


def check_changes(repository, sha, output):
    # Read the actual tag, including annotated tag peeling, rather than a
    # release's target_commitish (often simply "main" on GitHub).
    release = nightly_release(repository)
    tag = tag_state()
    change = should_build(sha, tag, release)
    print(f"Nightly source: {sha}; published tag: {tag.commit if tag else 'none'}; build: {change}")
    with Path(output).open("a", encoding="utf-8") as handle:
        handle.write(f"has_changes={str(change).lower()}\nsha={sha}\n")
    return change


def read_regular_file(path, *, max_size=None):
    if path.is_symlink() or not path.is_file() or path.stat().st_size == 0:
        raise NightlyError(f"missing or empty {path.name}")
    if max_size is not None and path.stat().st_size > max_size:
        raise NightlyError(f"oversized {path.name}")
    return path


def file_sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def expected_file(directory, name, *, max_size=None):
    # upload-artifact preserves paths relative to their common ancestor (for
    # Windows the ZIP and MSIX are in different folders). Search only within
    # this platform artifact, rejecting ambiguity and symlinks.
    candidates = list(directory.rglob(name)) if directory.is_dir() else []
    if len(candidates) != 1:
        reason = "missing" if not candidates else "duplicate"
        raise NightlyError(f"{reason} {name}")
    path = candidates[0]
    if any(parent.is_symlink() for parent in path.parents if parent != directory.parent):
        raise NightlyError(f"symlink in path for {name}")
    return read_regular_file(path, max_size=max_size)


def checksum_pair(directory, asset_name):
    asset = expected_file(directory, asset_name)
    checksum = expected_file(directory, asset_name + ".sha256", max_size=4096)
    # Linux/macOS use sha256sum/shasum, Windows Get-FileHash writes the raw hex.
    try:
        content = checksum.read_text(encoding="utf-8-sig").strip()
    except UnicodeError as exc:
        raise NightlyError(f"invalid encoding in {checksum.name}") from exc
    match = re.fullmatch(r"([0-9a-fA-F]{64})(?:[ \t]+\*?([^\r\n]+))?", content)
    if not match or (match.group(2) is not None and match.group(2) != asset.name):
        raise NightlyError(f"invalid checksum format for {asset.name}")
    if file_sha256(asset) != match.group(1).lower():
        raise NightlyError(f"checksum mismatch for {asset.name}")
    return [asset, checksum]


@dataclass
class Artifacts:
    files: list
    built: list
    unavailable: dict
    warnings: list


def collect_artifacts(root):
    result = Artifacts([], [], {}, [])
    for platform, name in PLATFORMS.items():
        directory = root / f"nightly-{platform}"
        try:
            if directory.is_symlink():
                raise NightlyError("unexpected symlink artifact directory")
            files = checksum_pair(directory, name)
            if platform == "android":
                cert = expected_file(directory, ANDROID_CERT, max_size=4096)
                if cert.read_text(encoding="utf-8-sig").strip().lower() != ANDROID_CERT_SHA256:
                    raise NightlyError("Android signing certificate does not match the retained release key")
                files.append(cert)
            elif platform == "windows":
                # Portable ZIP is the required deliverable. The separately
                # packaged MSIX is optional, but never upload it unverified.
                try:
                    files.extend(checksum_pair(directory, WINDOWS_MSIX))
                except (NightlyError, OSError) as exc:
                    result.warnings.append(f"Windows MSIX omitted: {exc}")
            result.files.extend(files)
            result.built.append(platform)
        except (NightlyError, OSError, UnicodeError) as exc:
            result.unavailable[platform] = str(exc)
    if not result.built:
        raise NightlyError(f"No usable platform artifacts: {result.unavailable}")
    return result


def release_notes(repository, sha, artifacts, *, completed):
    date = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    lines = [
        f"Automated nightly build from `main` ({date}).",
        f"Source commit: [`{sha}`](https://github.com/{repository}/commit/{sha}).",
        "",
        "### Available platforms",
        *[f"- {platform}" for platform in artifacts.built],
    ]
    if artifacts.unavailable:
        lines += ["", "### Missing or invalid platforms (not included)"]
        lines += [f"- {platform}: {reason}" for platform, reason in artifacts.unavailable.items()]
    if artifacts.warnings:
        lines += ["", "### Additional omitted assets", *[f"- {warning}" for warning in artifacts.warnings]]
    lines += [
        "",
        "All included binaries have matching SHA-256 files. Missing platforms contain no stale assets from a prior build.",
        "",
        f"This rolling prerelease may be unstable. For production use, see the [latest stable release](https://github.com/{repository}/releases/latest).",
    ]
    if completed:
        lines += ["", RELEASE_MARKER.format(sha)]
    return "\n".join(lines) + "\n"


def assert_uploaded(stage, artifacts):
    actual = {asset["name"]: asset for asset in stage.get("assets", [])}
    expected = {path.name: path for path in artifacts.files}
    if set(actual) != set(expected):
        raise NightlyError("Staged draft assets do not match the current run's verified artifacts")
    for name, path in expected.items():
        asset = actual[name]
        if asset.get("state") != "uploaded" or asset.get("size") != path.stat().st_size:
            raise NightlyError(f"Staged upload incomplete: {name}")
        # GitHub can report the upload digest; check it when available.
        digest = asset.get("digest")
        if digest and digest.lower() != "sha256:" + file_sha256(path):
            raise NightlyError(f"Staged upload digest mismatch: {name}")


def publish(repository, sha, root):
    old = nightly_release(repository)
    old_tag = tag_state()
    if not should_build(sha, old_tag, old):
        print(f"Nightly {sha} is already published; no update needed")
        return
    artifacts = collect_artifacts(root)
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%d")
    title = f"CrisperWeaver Nightly ({now})"
    stage_tag = f"nightly-stage-{sha[:12]}-{uuid.uuid4().hex[:12]}"
    stage = gh_api(
        f"repos/{repository}/releases",
        method="POST",
        data={
            "tag_name": stage_tag, "target_commitish": sha, "name": title,
            "draft": True, "prerelease": True, "make_latest": "false",
            "body": release_notes(repository, sha, artifacts, completed=False),
        },
    )
    stage_id = stage["id"]
    print(f"Staging {len(artifacts.files)} assets in private draft release {stage_id}")
    # No public release/tag is changed before all upload and integrity checks.
    try:
        run("gh", "release", "upload", stage_tag, "--repo", repository, *[str(p.resolve()) for p in artifacts.files])
        staged = gh_api(release_path(repository, stage_id))
        if staged.get("draft") is not True or staged.get("tag_name") != stage_tag:
            raise NightlyError("Unexpected staging release state")
        assert_uploaded(staged, artifacts)
    except (NightlyError, OSError):
        # Do not accumulate private drafts for transient upload failures. The
        # old nightly is untouched, and we only clean up our own known draft.
        try:
            failed_stage = gh_api(release_path(repository, stage_id), allow_missing=True)
            if failed_stage is not None and failed_stage.get("draft") is True and failed_stage.get("tag_name") == stage_tag:
                gh_api(release_path(repository, stage_id), method="DELETE")
        except (NightlyError, OSError) as exc:
            print(f"Could not clean failed draft {stage_tag}: {exc}", file=sys.stderr)
        print("Upload failed; old nightly was not changed.", file=sys.stderr)
        raise

    # Recheck to avoid replacing a newer release during the upload. Workflow
    # concurrency serializes scheduled/manual builds; the git lease also
    # rejects external changes to the rolling tag.
    current = nightly_release(repository)
    # Download counters can change while people use the old release; compare
    # only identity/publication data rather than the entire response.
    def release_identity(release):
        return tuple(release.get(k) for k in ("id", "tag_name", "draft", "prerelease", "body")) if release else None

    if release_identity(current) != release_identity(old) or tag_state() != old_tag:
        raise NightlyError(f"Nightly changed during staging; old release retained, draft {stage_tag} retained")
    ref = f"refs/tags/{NIGHTLY}"
    lease = old_tag.oid if old_tag else ""
    moved_tag = False
    try:
        # Acquire the rolling-tag lease before deleting the old release. If
        # another publisher moved it, our push fails and the old release stays.
        run("git", "push", f"--force-with-lease={ref}:{lease}", "origin", f"{sha}:{ref}")
        moved_tag = True
        if tag_state() != TagState(sha, sha):
            raise NightlyError("Remote nightly tag does not point to the exact source SHA")
        if old is not None:
            # The assets are already fully staged; remove only old metadata.
            gh_api(release_path(repository, old["id"]), method="DELETE")
        released = gh_api(
            release_path(repository, stage_id), method="PATCH",
            data={
                "tag_name": NIGHTLY, "target_commitish": sha, "name": title,
                "draft": False, "prerelease": True, "make_latest": "false",
                "body": release_notes(repository, sha, artifacts, completed=True),
            },
        )
        if released.get("tag_name") != NIGHTLY or released.get("draft") is not False or released.get("prerelease") is not True:
            raise NightlyError("Unexpected published release state")
    except (NightlyError, OSError):
        # If deletion failed and the old release still exists, undo our move
        # with a lease so its tag again matches its assets. If deletion did
        # succeed, retain the fully uploaded stage for recovery instead.
        if moved_tag and old_tag is not None and old is not None:
            try:
                surviving = nightly_release(repository)
                if release_identity(surviving) == release_identity(old):
                    run("git", "push", f"--force-with-lease={ref}:{sha}", "origin", f"{old_tag.oid}:{ref}")
            except (NightlyError, OSError) as exc:
                print(f"Could not restore prior nightly tag: {exc}", file=sys.stderr)
        print(f"Publication failed. Draft {stage_tag} (ID {stage_id}) may be recoverable; next nightly will retry if publication is incomplete.", file=sys.stderr)
        raise

    # GitHub normally creates no tag for a draft. If one was created, delete
    # only our staging tag, transactionally, and never touch other tags.
    staged_ref = tag_state(stage_tag)
    if staged_ref is not None:
        ref = f"refs/tags/{stage_tag}"
        if staged_ref.commit == sha:
            run("git", "push", f"--force-with-lease={ref}:{staged_ref.oid}", "origin", f":{ref}")
    print(f"Published {sha}: {', '.join(artifacts.built)}")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    for name in ("check", "publish"):
        command = sub.add_parser(name)
        command.add_argument("--sha", required=True)
        command.add_argument("--repository", default=os.environ.get("GITHUB_REPOSITORY"))
        if name == "check":
            command.add_argument("--output", required=True)
        else:
            command.add_argument("--artifacts", required=True, type=Path)
    args = parser.parse_args(argv)
    try:
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", args.repository or ""):
            raise NightlyError("Set GITHUB_REPOSITORY (owner/repo) or pass --repository")
        sha = validate_sha(args.sha)
        verify_checkout(sha)
        if args.command == "check":
            check_changes(args.repository, sha, args.output)
        else:
            publish(args.repository, sha, args.artifacts)
    except (NightlyError, OSError) as exc:
        print(f"::error::{exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
