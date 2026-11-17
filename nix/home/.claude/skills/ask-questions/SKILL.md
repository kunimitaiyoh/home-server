---
name: ask-questions
description: Put every decision this conversation has handed to the user and that is still unanswered through AskUserQuestion. Use for /ask-questions.
disable-model-invocation: true
---

# Ask Pending Questions

Gather every matter in this conversation that was left for the user to decide and has not been answered yet:

- A choice you explicitly marked as awaiting the user's decision.
- A concern outside the requested scope that you raised in text for the user to rule on.
- A question you asked that the user did not answer.

Exclude anything the user has already settled.

If nothing is pending, say so in one sentence and stop.

Otherwise, put every item to the user through AskUserQuestion, in the order it came up in the conversation. If one call cannot hold them all, keep calling until every item has been asked. Put an item that depends on another item's answer in a call after that answer has been received.
