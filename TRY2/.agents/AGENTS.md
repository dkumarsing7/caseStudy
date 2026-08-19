# IBM i / PUB400 Development Rules

When working on IBM i code within this workspace, **ALWAYS run `upload.py` to push changes to PUB400** after modifying any `.RPGLE`, `.SQLRPGLE`, `.DSPF`, or `.CLLE` source files. This ensures that the code changes are correctly copied to the server and compiled before handing the session back to the user.

# Communication Guidelines

- **Clarify Ambiguity**: If a user's request is confusing, ambiguous, or lacks specific details (e.g., specifying which exact UI element should change, or which field to use), DO NOT make assumptions. Stop and ask the user directly for clarification before proceeding with any code changes.
