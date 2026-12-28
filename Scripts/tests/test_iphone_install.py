"""Exercise the iPhone install target without signing or touching a device."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

REPO = Path(__file__).resolve().parents[2]
APP_ID = "com.unidentifiedstealthstartup.ResetRadar"


class IPhoneInstallTests(unittest.TestCase):
    def run_install(self, build_status=0, listing="UDID-1 (UDID)", device=None,
                    target="dev-install-iphone"):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "Scripts").mkdir()
            shutil.copyfile(REPO / "Makefile", root / "Makefile")
            for name in ("install-iphone-app.sh", "run-with-timeout.py"):
                shutil.copy(REPO / "Scripts" / name, root / "Scripts" / name)
            (root / "Scripts/check-app-icons.py").write_text("")
            mocks = {
                "Scripts/generate-project.sh": "exit 0\n",
                "bin/xcodebuild": f'echo "build $*" >> "$CALLS"\nexit {build_status}\n',
                "bin/codesign": "exit 0\n",
                "bin/security": 'cat "$4"\n',
                "bin/xcrun": 'case "$*" in *"list devices"*) echo "$LISTING" ;; '
                             '*) echo "$*" >> "$CALLS" ;; esac\n',
            }
            (root / "bin").mkdir()
            for name, body in mocks.items():
                (root / name).write_text("#!/bin/sh\n" + body)
                (root / name).chmod(0o755)
            profiles = root / "Library/Developer/Xcode/UserData/Provisioning Profiles"
            profiles.mkdir(parents=True)
            old = time.time() - 3 * 86400
            for name, app_id, modified in (
                ("app", APP_ID, old), ("widget", APP_ID + ".Widgets", old),
                ("mac", APP_ID + "Mac", old), ("fresh", APP_ID, time.time()),
            ):
                path = profiles / f"{name}.mobileprovision"
                path.write_text(
                    '<plist version="1.0"><dict><key>Entitlements</key><dict>'
                    f"<key>application-identifier</key><string>TEAM.{app_id}</string>"
                    "</dict></dict></plist>"
                )
                os.utime(path, (modified, modified))
            env = os.environ | {
                "HOME": str(root), "PATH": f"{root / 'bin'}:{os.environ['PATH']}",
                "CALLS": str(root / "calls"), "LISTING": listing,
            }
            env.pop("DEVICE", None)
            command = ["make", target] + ([f"DEVICE={device}"] if device else [])
            result = subprocess.run(
                command, cwd=root, env=env, capture_output=True, text=True, timeout=60,
            )
            calls = (root / "calls").read_text() if (root / "calls").exists() else ""
            return result, calls, {path.stem for path in profiles.iterdir()}

    def test_installs_and_launches_with_old_profiles_retired(self):
        result, calls, profiles = self.run_install()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("-configuration Development -destination platform=iOS,id=UDID-1", calls)
        self.assertIn("CODE_SIGNING_ALLOWED=YES", calls)
        self.assertIn("device install app --device UDID-1", calls)
        self.assertIn(f"--device UDID-1 {APP_ID}", calls)
        self.assertEqual(profiles, {"mac", "fresh"})

    def test_release_target_and_alias_install_release(self):
        for target in ("rel-install-iphone", "install-iphone"):
            with self.subTest(target=target):
                result, calls, _ = self.run_install(target=target)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn("-configuration Release", calls)
                self.assertIn("Release-iphoneos/ResetRadar.app", calls)

    def test_failed_build_restores_profiles_and_does_not_install(self):
        result, calls, profiles = self.run_install(build_status=65)
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("install app", calls)
        self.assertEqual(profiles, {"app", "widget", "mac", "fresh"})

    def test_device_override_with_spaces(self):
        result, calls, _ = self.run_install(listing="", device="My Phone")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("install app --device My Phone", calls)

    def test_no_iphone_stops_before_building(self):
        result, calls, _ = self.run_install(listing="")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("no paired iPhone", result.stderr)
        self.assertEqual(calls, "")


if __name__ == "__main__":
    unittest.main()
