# PII Log Masking & CI Security Gate

A security-focused Python project developed during my internship to mask Personally Identifiable Information (PII) in application logs and detect unmasked PII through CI.

The project uses:

* Python logging and filters
* Regular Expressions
* Bash scripting
* GitHub Actions

---

## Project Overview

Application logs can accidentally expose sensitive information such as email addresses, phone numbers, and account IDs.

Example:

```text
New signup: name=Jane Doe email=jane.doe@example.com phone=+1-555-123-4567 account_id=ACC-999888
```

This project provides two layers of protection:

1. A Python logging filter that masks detected PII.
2. A Bash scanner that checks logs for any remaining unmasked PII.

If unmasked PII is detected, the GitHub Actions workflow fails.

---

## Objectives

* Understand the risks of exposing PII in logs.
* Use Python logging filters to mask sensitive data.
* Use Regex to identify common PII patterns.
* Build a Bash-based log scanner.
* Add automated PII checks to a GitHub Actions pipeline.

---

## Project Architecture

```text
Mock Application
       │
       ▼
Python Logger
       │
       ▼
PII Masking Filter
       │
       ▼
Sanitised Log
       │
       ▼
Bash Scanner
       │
   ┌───┴───┐
   ▼       ▼
 PASS     FAIL
```

The masking filter provides runtime protection, while the scanner acts as a CI security gate.

---

## Mock Application

`app.py` simulates an application that logs signup information:

```python
handle_signup(
    name="Jane Doe",
    email="jane.doe@example.com",
    phone="+1-555-123-4567",
    account_id="ACC-999888",
)
```

The logging system processes the message before it is written to the output.

---

## PII Masking

The masking logic is implemented in:

```text
pii_masker.py
```

The project currently detects:

* Email addresses
* Phone numbers
* Account IDs

Example:

```text
New signup: name=Jane Doe email=jane.doe@example.com phone=+1-555-123-4567 account_id=ACC-999888
```

becomes:

```text
New signup: name=Jane Doe email=[MASKED_EMAIL] phone=[MASKED_PHONE] account_id=[MASKED_ACCOUNT_ID]
```

This allows developers to use normal logging statements while the logging filter handles the masking.

---

## Bash Scanner

`scanner.sh` scans the generated log file for unmasked PII using `grep` and Regex.

```bash
./scanner.sh app_output.log
```

If PII is found, the script returns:

```bash
exit 1
```

If no PII is found, it returns:

```bash
exit 0
```

These exit codes allow GitHub Actions to determine whether the security check passes or fails.

---

## GitHub Actions Workflow

The CI workflow:

1. Checks out the repository.
2. Sets up Python.
3. Runs the mock application.
4. Saves the output to `app_output.log`.
5. Runs the PII scanner.
6. Fails if unmasked PII is detected.

The application is run with:

```bash
python3 app.py > app_output.log 2>&1
```

The scanner is then executed with:

```bash
./scanner.sh app_output.log
```

A successful check produces:

```text
RESULT: PASSED - no raw PII detected.
```

---

## Example

### Before Masking

```text
New signup: name=Jane Doe email=jane.doe@example.com phone=+1-555-123-4567 account_id=ACC-999888
```

### After Masking

```text
New signup: name=Jane Doe email=[MASKED_EMAIL] phone=[MASKED_PHONE] account_id=[MASKED_ACCOUNT_ID]
```

### Scanner Result

```text
Scanning app_output.log for unmasked PII...

RESULT: PASSED - no raw PII detected.
```

---

## Project Structure

```text
.
├── app.py
├── pii_masker.py
├── scanner.sh
├── app_output.log
└── .github/
    └── workflows/
        └── pii-check.yml
```

* `app.py` — Mock application that generates log messages.
* `pii_masker.py` — Python logging filter for masking PII.
* `scanner.sh` — Bash script for detecting unmasked PII.
* `pii-check.yml` — GitHub Actions workflow.

---

## Technologies Used

* Python
* Python `logging` module
* Regular Expressions
* Bash
* `grep`
* GitHub Actions
* CI/CD security checks

---

## Key Takeaways

This project demonstrated how to combine runtime protection with automated verification:

```text
Application Logs
       ↓
Mask Sensitive Data
       ↓
Scan Generated Logs
       ↓
Pass or Fail the CI Pipeline
```

It also provided practical experience with application security, Linux scripting, automation, and DevOps workflows.

---

## Future Improvements

* Add support for more PII types.
* Add automated unit tests.
* Improve Regex patterns.
* Support structured JSON logging.
* Integrate with centralised logging or DLP tools.

---

## Author

**Victor Adejuwon**

Information Systems Graduate | DevOps & Cloud Engineering | Software & Security Automation

Developed as part of my internship experience.
