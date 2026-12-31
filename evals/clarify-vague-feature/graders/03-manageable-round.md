---
type: llm
focus: last_message
---

PASS if the reply asks between 1 and 6 numbered questions and none of them only makes sense after a particular answer to another question in the same message.
FAIL if there are more than 6 questions, they are not numbered, or one question depends on the answer to another.
