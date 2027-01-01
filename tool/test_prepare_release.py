"""Regression checks for the Terra Vitae release notes."""

import unittest

from prepare_release import additions


class ReleaseNotesTest(unittest.TestCase):
    title = "# Terra Vitae\n\n"
    previous = title + "## Terra Vitae, Update 2\n\n- Previous notes.\n"
    entry = "## Terra Vitae, Update 3\n\n- New notes."
    current = title + entry + "\n\n" + previous[len(title):]

    def test_only_new_section_is_attached(self):
        self.assertEqual(additions(self.current, self.previous), ("Update 3", self.entry))

    def test_stale_or_incomplete_log_is_rejected(self):
        for bad in (
            self.previous,
            self.current.replace("Update 3", "Update 2"),
            self.current.replace("- New notes.", "No bullets"),
            self.current.replace("Previous notes.", "Changed older notes."),
        ):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                additions(bad, self.previous)


if __name__ == "__main__":
    unittest.main()
