# Implementation Plan - Remove Hardcoded Secrets and Fix Git Push

GitHub's secret scanning has blocked your push because it detected a sensitive API key in `lib/core/utils/pesaguard_ai_service.dart`. To resolve this, we need to remove the hardcoded key from the codebase and implement a secure way to manage it.

## User Review Required

> [!CAUTION]
> **Hardcoding API keys in public repositories is a major security risk.**
> I will replace the hardcoded key with an environment variable configuration. You will need to provide the key at runtime or via a local configuration file that is **not** committed to Git.

## Proposed Changes

### [pesaguard]

#### [MODIFY] [pesaguard_ai_service.dart](file:///home/bree/Desktop/pesaguard/lib/core/utils/pesaguard_ai_service.dart)
- Remove the hardcoded `_apiKey` string.
- Use `String.fromEnvironment('GEMINI_API_KEY')` to fetch the key dynamically.

#### [MODIFY] [.gitignore](file:///home/bree/Desktop/pesaguard/.gitignore)
- Add `.env` and `*secret*` patterns to prevent accidental leaks in the future.

## Verification Plan

### Automated Tests
- Run `analyze_file` to ensure the code still compiles.

### Manual Verification
- To run the app with the API key, you will now need to use:
  ```bash
  flutter run --dart-define=GEMINI_API_KEY=your_actual_key_here
  ```
- This keeps your secret out of the code and Git history.

---

### Note on Git History
> [!WARNING]
> Because the secret was already committed, simply removing it from the latest commit might not be enough for GitHub if the blocked commit is still part of the push. You may need to:
> 1. Use the URL GitHub provided to "allow" the secret if you're sure it's revoked or okay.
> 2. Or, reset your commit history to remove that specific commit before pushing again.
