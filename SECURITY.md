# Security Policy

## Supported Versions

This is a school/practice iOS project and does not currently publish versioned releases. Security fixes should target the active default branch first, then be merged to any maintained development branch.

## Reporting a Vulnerability

Please open a private vulnerability report through GitHub security advisories when available. If private advisories are not enabled for the repository, open an issue without including exploit details, secrets, personal data, or sensitive logs.

Useful report details include:

- Affected file or workflow.
- Steps to reproduce.
- Expected and actual behavior.
- Any dependency, API, or iOS version involved.
- Suggested fix, if known.

## Security Automation

The repository includes GitHub Actions jobs for CodeQL Swift analysis, dependency review on pull requests, and SwiftLint quality checks. Dependabot is configured for GitHub Actions workflow updates.
