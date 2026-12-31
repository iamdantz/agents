#!/usr/bin/env bash
set -eu
mkdir -p app
cat > README.md <<'X'
# Fieldnotes
Internal notes app for a 40-person consulting firm. Everyone signs in with the company account.
Notes often contain client names. Stack: Python, SQLite. Email is sent through `app/mail.py`.
X
cat > app/models.py <<'X'
SCHEMA = """
CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT UNIQUE, team TEXT NOT NULL);
CREATE TABLE notes (id INTEGER PRIMARY KEY, owner_id INTEGER NOT NULL REFERENCES users(id),
                    title TEXT, body TEXT, updated_at TEXT);
"""
X
cat > app/notes.py <<'X'
def get_note(db, user, note_id):
    row = db.execute("SELECT * FROM notes WHERE id = ?", (note_id,)).fetchone()
    if row is None or row["owner_id"] != user["id"]:
        raise PermissionError("not your note")
    return row

def save_note(db, user, note_id, body, now):
    get_note(db, user, note_id)
    db.execute("UPDATE notes SET body = ?, updated_at = ? WHERE id = ?", (body, now, note_id))
X
cat > app/mail.py <<'X'
def send(to, subject, text): ...
X
