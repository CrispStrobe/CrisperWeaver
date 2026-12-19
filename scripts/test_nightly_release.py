import hashlib
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import nightly_release as nr


SHA = "a" * 40
OLD = "b" * 40
REPO = "CrispStrobe/CrisperWeaver"


def release(sha=SHA):
    return {
        "id": 12, "tag_name": "nightly", "prerelease": True, "draft": False,
        "target_commitish": "main", "body": nr.RELEASE_MARKER.format(sha),
    }


def asset(directory, name, *, body=b"example binary bytes", checksum=None, raw=False):
    directory.mkdir(parents=True, exist_ok=True)
    path = directory / name
    path.write_bytes(body)
    digest = checksum if checksum is not None else hashlib.sha256(body).hexdigest()
    suffix = "" if raw else f"  {name}"
    (directory / (name + ".sha256")).write_text(digest + suffix + "\n")
    return path


class ChangeGuardTests(unittest.TestCase):
    def test_same_actual_tag_and_completion_marker_skips_even_target_is_main(self):
        self.assertFalse(nr.should_build(SHA, nr.TagState(OLD, SHA), release()))

    def test_new_source_or_missing_tag_or_release_builds(self):
        self.assertTrue(nr.should_build(SHA, nr.TagState(OLD, OLD), release(OLD)))
        self.assertTrue(nr.should_build(SHA, None, release()))
        self.assertTrue(nr.should_build(SHA, nr.TagState(SHA, SHA), None))

    def test_incomplete_or_draft_release_retries(self):
        self.assertTrue(nr.should_build(SHA, nr.TagState(SHA, SHA), dict(release(), body="incomplete")))
        self.assertTrue(nr.should_build(SHA, nr.TagState(SHA, SHA), dict(release(), draft=True)))

    @patch.object(nr, "gh_api", return_value=dict(release(), prerelease=False))
    def test_refuses_to_replace_stable_nightly(self, api):
        with self.assertRaisesRegex(nr.NightlyError, "non-prerelease"):
            nr.nightly_release(REPO)

    @patch.object(nr, "run", return_value=subprocess.CompletedProcess([], 0, f"{OLD}\trefs/tags/nightly\n{SHA}\trefs/tags/nightly^{{}}\n", ""))
    def test_resolves_annotated_tag_and_records_unpeeled_oid(self, run):
        self.assertEqual(nr.tag_state(), nr.TagState(OLD, SHA))
        run.assert_called_once_with("git", "ls-remote", "--tags", "origin", "refs/tags/nightly", "refs/tags/nightly^{}")

    @patch.object(nr, "run")
    def test_missing_release_is_only_404_not_auth_or_transport_failure(self, run):
        run.return_value = subprocess.CompletedProcess([], 1, 'HTTP/2.0 404 Not Found\nContent-Type: application/json\n\n{"message":"Not Found"}', "gh: Not Found (HTTP 404)")
        self.assertIsNone(nr.nightly_release(REPO))
        for response in (
            subprocess.CompletedProcess([], 1, 'HTTP/2.0 403 Forbidden\n\n{}', "gh: Forbidden"),
            subprocess.CompletedProcess([], 1, "", "gh: failed to connect"),
        ):
            run.return_value = response
            with self.assertRaises(nr.NightlyError):
                nr.nightly_release(REPO)

    @patch.object(nr, "nightly_release", return_value=release())
    @patch.object(nr, "tag_state", return_value=nr.TagState(SHA, SHA))
    def test_guard_output_contains_exact_sha_and_skip(self, tag, api):
        with tempfile.TemporaryDirectory() as tmp:
            output = Path(tmp) / "github_output"
            self.assertFalse(nr.check_changes(REPO, SHA, output))
            self.assertEqual(output.read_text(), f"has_changes=false\nsha={SHA}\n")

    def test_actual_git_annotated_tag_and_compare_and_swap_on_local_remote(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            subprocess.run(["git", "init", "--bare", str(root / "remote")], capture_output=True, check=True)
            subprocess.run(["git", "init", str(root / "checkout")], capture_output=True, check=True)
            before = Path.cwd()
            try:
                os.chdir(root / "checkout")
                nr.run("git", "config", "user.name", "Nightly Test")
                nr.run("git", "config", "user.email", "nightly@example.invalid")
                nr.run("git", "remote", "add", "origin", str(root / "remote"))
                nr.run("git", "commit", "--allow-empty", "-m", "old")
                old_commit = nr.run("git", "rev-parse", "HEAD").stdout.strip()
                nr.run("git", "tag", "-a", "nightly", "-m", "old nightly")
                nr.run("git", "push", "origin", "nightly")
                old_tag = nr.tag_state()
                self.assertEqual(old_tag.commit, old_commit)
                self.assertNotEqual(old_tag.oid, old_commit)
                nr.run("git", "commit", "--allow-empty", "-m", "new")
                new_commit = nr.run("git", "rev-parse", "HEAD").stdout.strip()
                ref = "refs/tags/nightly"
                nr.run("git", "push", f"--force-with-lease={ref}:{old_tag.oid}", "origin", f"{new_commit}:{ref}")
                self.assertEqual(nr.tag_state(), nr.TagState(new_commit, new_commit))
                with self.assertRaises(nr.NightlyError):
                    nr.run("git", "push", f"--force-with-lease={ref}:{old_tag.oid}", "origin", f"{old_commit}:{ref}")
                self.assertEqual(nr.tag_state(), nr.TagState(new_commit, new_commit))
            finally:
                os.chdir(before)


class ArtifactTests(unittest.TestCase):
    def test_nested_windows_sha_and_partial_release_notes(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            asset(root / "nightly-windows" / "build" / "runner", nr.PLATFORMS["windows"], raw=True)
            asset(root / "nightly-macos", nr.PLATFORMS["macos"])
            asset(root / "nightly-linux", nr.PLATFORMS["linux"], checksum="0" * 64)
            artifacts = nr.collect_artifacts(root)
            self.assertEqual(artifacts.built, ["macos", "windows"])
            self.assertEqual(set(artifacts.unavailable), {"linux", "android", "ios"})
            self.assertIn("checksum mismatch", artifacts.unavailable["linux"])
            self.assertIn("Windows MSIX omitted", artifacts.warnings[0])
            notes = nr.release_notes(REPO, SHA, artifacts, completed=True)
            self.assertIn(nr.RELEASE_MARKER.format(SHA), notes)
            self.assertIn("Missing or invalid", notes)
            self.assertIn("linux: checksum mismatch", notes)
            self.assertNotIn(nr.RELEASE_MARKER.format(SHA), nr.release_notes(REPO, SHA, artifacts, completed=False))

    def test_android_cert_verifies_and_optional_nested_msix_is_included(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            android = root / "nightly-android"
            asset(android, nr.PLATFORMS["android"])
            (android / nr.ANDROID_CERT).write_text(nr.ANDROID_CERT_SHA256 + "\n")
            windows = root / "nightly-windows"
            asset(windows / "nested", nr.PLATFORMS["windows"], raw=True)
            asset(windows, nr.WINDOWS_MSIX, raw=True)
            artifacts = nr.collect_artifacts(root)
            self.assertEqual(artifacts.built, ["windows", "android"])
            self.assertEqual(len(artifacts.files), 7)
            self.assertEqual(artifacts.warnings, [])
            (android / nr.ANDROID_CERT).write_text("b" * 64)
            artifacts = nr.collect_artifacts(root)
            self.assertIn("certificate", artifacts.unavailable["android"])

    def test_duplicate_basename_and_all_invalid_stop_publication(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            asset(root / "nightly-linux", nr.PLATFORMS["linux"])
            asset(root / "nightly-linux" / "duplicate", nr.PLATFORMS["linux"])
            with self.assertRaisesRegex(nr.NightlyError, "duplicate"):
                nr.collect_artifacts(root)


class PublicationTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        asset(self.root / "nightly-linux", nr.PLATFORMS["linux"])
        self.files = nr.collect_artifacts(self.root).files
        self.old = release(OLD)
        self.old_tag = nr.TagState(OLD, OLD)
        self.events = []

    def fake_publish(self, *, incomplete=False):
        state = {"tag": self.old_tag, "old": self.old, "stage": None}

        def api(endpoint, *, method="GET", data=None, allow_missing=False):
            self.events.append((method, endpoint, data))
            if endpoint.endswith("/releases/tags/nightly"):
                return state["old"]
            if method == "POST":
                self.assertTrue(data["draft"])
                self.assertTrue(data["prerelease"])
                self.assertEqual(data["make_latest"], "false")
                self.assertEqual(data["target_commitish"], SHA)
                self.assertNotIn(nr.RELEASE_MARKER.format(SHA), data["body"])
                state["stage"] = {**data, "id": 34}
                return state["stage"]
            if method == "GET":
                return {**state["stage"], "assets": [{"name": f.name, "size": f.stat().st_size, "state": "uploaded"} for f in self.files] if not incomplete else []}
            if method == "DELETE":
                if endpoint.endswith("/34"):
                    self.assertTrue(incomplete)
                    state["stage"] = None
                else:
                    self.assertTrue(endpoint.endswith("/12"))
                    state["old"] = None
                return None
            if method == "PATCH":
                self.assertTrue(endpoint.endswith("/34"))
                self.assertEqual(data["tag_name"], "nightly")
                self.assertFalse(data["draft"])
                self.assertTrue(data["prerelease"])
                self.assertEqual(data["make_latest"], "false")
                self.assertIn(nr.RELEASE_MARKER.format(SHA), data["body"])
                return data
            self.fail(f"Unexpected API call {method} {endpoint}")

        def run(*args, **kwargs):
            self.events.append(args)
            if args[:2] == ("git", "push"):
                self.assertIn(f"{SHA}:refs/tags/nightly", args)
                self.assertIn(f"--force-with-lease=refs/tags/nightly:{OLD}", args)
                state["tag"] = nr.TagState(SHA, SHA)
            return subprocess.CompletedProcess(args, 0, "", "")

        def tag(tag_name=nr.NIGHTLY):
            return state["tag"] if tag_name == "nightly" else None

        with patch.object(nr, "gh_api", side_effect=api), patch.object(nr, "run", side_effect=run), patch.object(nr, "tag_state", side_effect=tag):
            nr.publish(REPO, SHA, self.root)

    def test_stages_validated_assets_before_replacing_only_rolling_release(self):
        self.fake_publish()
        methods = [event[0] for event in self.events]
        self.assertLess(methods.index("POST"), methods.index("gh"))
        self.assertLess(methods.index("gh"), methods.index("git"))
        self.assertLess(methods.index("git"), methods.index("DELETE"))
        self.assertLess(methods.index("DELETE"), methods.index("PATCH"))

    def test_incomplete_draft_never_deletes_release_or_moves_tag(self):
        with self.assertRaisesRegex(nr.NightlyError, "Staged draft assets"):
            self.fake_publish(incomplete=True)
        methods = [event[0] for event in self.events]
        self.assertFalse(any(event[0] == "DELETE" and event[1].endswith("/12") for event in self.events))
        self.assertTrue(any(event[0] == "DELETE" and event[1].endswith("/34") for event in self.events))
        self.assertNotIn("git", methods)
        self.assertNotIn("PATCH", methods)


if __name__ == "__main__":
    unittest.main()
