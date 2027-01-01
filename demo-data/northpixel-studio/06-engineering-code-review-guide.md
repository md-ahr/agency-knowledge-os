# Engineering Code Review Guide

Owner: Engineering Lead. Last updated: 8 November 2026.

## Pull request rules

Pull requests should stay under 400 changed lines where possible. The description must explain what changed, why, and how it was tested. Screenshots are required for UI changes. A pull request needs one approval from a developer who is not the author. Authors never merge their own pull request without approval, except for documented hotfixes approved by the engineering lead.

## Review timeline

Reviewers respond within one business day. If a pull request waits more than 2 business days, the author pings the reviewer in Slack and mentions the team lead. Urgent hotfix reviews should happen within 2 hours during business hours.

## What reviewers check

Reviewers check correctness, security, error handling, naming, and test coverage. User input must be validated on the server. Secrets must never be committed. Database queries must avoid N+1 patterns on list pages. New dependencies need a short justification in the pull request description.

## Testing standards

Business logic needs unit tests. Payment, auth, and checkout flows need integration tests. The full test suite must pass in CI before merge. Coverage target is 80 percent for new backend modules. Frontend components with complex state need component tests.

## Branch and release rules

Feature branches are named feature/short-description. Bugfix branches are named fix/short-description. The main branch is protected and always deployable. Force pushing to main or develop is forbidden. Hotfixes branch from main and are merged back into develop the same day.
