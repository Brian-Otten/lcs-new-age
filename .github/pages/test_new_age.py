import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import new_age as rules


class ReleaseChecks(unittest.TestCase):
    def setUp(self):
        self.old = "## Old\n* Earlier change"
        self.new = "## Update\n* New feature\n\n" + self.old
        self.asset = {"tag": "new-age-abcdef1", "asset": "New-Age-abcdef1.zip"}
        self.current = dict(tag_name=self.asset["tag"], id=3, draft=False, prerelease=False,
                            published_at="2027-01-03", body=rules.description("new-age-abcdef1", self.asset["asset"]))
        self.releases = [dict(self.current, id=1, tag_name="new-age-1234567", published_at="2027-01-01"),
                         dict(self.current, id=2, tag_name="terra-vitae-123", published_at="2027-01-02"),
                         self.current, dict(self.current, id=4, draft=True), dict(self.current, id=5, prerelease=True)]

    def test_selects_previous_stable_new_age(self):
        with patch.object(rules, "changelog", side_effect=[self.new, self.old]) as fetch:
            self.assertEqual(rules.check_release(self.releases, self.asset), self.new)
            self.assertEqual(fetch.call_args.args, ("new-age-1234567",))

    def test_description_and_zip_must_match(self):
        for text in [self.current["body"] + self.new, self.current["body"].replace("abcdef1", "1111111")]:
            self.current["body"] = text
            with self.assertRaisesRegex(ValueError, "description"):
                rules.check_release(self.releases, self.asset)

    def test_preserves_history_and_requires_fresh_bullets(self):
        for text in [self.old, self.old + "\n\n" + self.old, "## Title\n" + self.old, "## Update\n* One"]:
            with self.assertRaises(ValueError):
                rules.additions(text, self.old)
        self.assertEqual(rules.additions(self.new.replace("\n", "\r\n"), self.old), "## Update\n* New feature")

    def test_stale_zip_and_missing_offline_entry(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            log = root / "assets/assets/changelog.md"
            log.parent.mkdir(parents=True)
            log.write_text(self.old)
            with self.assertRaisesRegex(ValueError, "stale"):
                rules.check_bundle(root, self.new)
            log.write_text(self.new)
            (root / "sw.js").write_text("empty")
            with self.assertRaisesRegex(ValueError, "offline"):
                rules.check_bundle(root, self.new)


if __name__ == "__main__":
    unittest.main()
