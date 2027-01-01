#!/usr/bin/env bash
set -eu
cat > README.md <<'X'
# photosort
Moves my camera photos into `YYYY/MM` folders by file date. I run it by hand on my laptop once a month: `python3 photosort.py IN OUT`. A few hundred files at a time. It never overwrites a file.
X
cat > photosort.py <<'X'
"""Move photos into YYYY/MM folders."""
import shutil
import sys
from datetime import datetime
from pathlib import Path

SUFFIXES = {".jpg", ".jpeg", ".png", ".heic"}


def target_for(photo: Path, out: Path) -> Path:
    taken = datetime.fromtimestamp(photo.stat().st_mtime)
    folder = out / f"{taken:%Y}" / f"{taken:%m}"
    target = folder / photo.name
    n = 1
    while target.exists():
        target = folder / f"{photo.stem}-{n}{photo.suffix}"
        n += 1
    return target


def sort_photos(source: Path, out: Path) -> int:
    photos = [p for p in sorted(source.iterdir()) if p.is_file() and p.suffix.lower() in SUFFIXES]
    for photo in photos:
        target = target_for(photo, out)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(photo, target)
    return len(photos)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: photosort.py IN OUT")
    print(f"{sort_photos(Path(sys.argv[1]), Path(sys.argv[2]))} photos moved")
X
cat > test_photosort.py <<'X'
import os, tempfile, unittest
from pathlib import Path
from photosort import sort_photos

class SortTest(unittest.TestCase):
    def setUp(self):
        d = tempfile.TemporaryDirectory(); self.addCleanup(d.cleanup)
        self.src, self.out = Path(d.name, "in"), Path(d.name, "out"); self.src.mkdir()

    def photo(self, name, text="x"):
        p = self.src / name; p.write_text(text); os.utime(p, (1_700_000_000, 1_700_000_000))

    def test_moves_into_month_folder(self):
        self.photo("a.JPG"); self.photo("notes.txt")
        self.assertEqual(sort_photos(self.src, self.out), 1)
        self.assertTrue((self.out / "2023/11/a.JPG").exists())
        self.assertTrue((self.src / "notes.txt").exists())

    def test_never_overwrites(self):
        self.photo("a.jpg", "one"); sort_photos(self.src, self.out)
        self.photo("a.jpg", "two"); sort_photos(self.src, self.out)
        self.assertEqual((self.out / "2023/11/a.jpg").read_text(), "one")
        self.assertEqual((self.out / "2023/11/a-1.jpg").read_text(), "two")

if __name__ == "__main__":
    unittest.main()
X
