# QA and Release Checklist

Owner: QA Lead. Last updated: 2 December 2026.

## Before QA

The developer confirms the feature works on staging, removes console errors, and updates the Linear ticket with test notes. QA does not start on tickets without acceptance criteria. Test data must not contain real customer information.

## Functional checks

Test every form with valid and invalid input. Check login, password reset, checkout, and payment flows end to end. Verify email notifications arrive and links inside emails open the correct page. Test search, filters, and pagination with empty results. Confirm 404 and error pages show helpful messages.

## Browser and device checks

We support the latest two versions of Chrome, Safari, Firefox, and Edge. Mobile testing covers iPhone Safari and Android Chrome at 360px and 390px widths. Layout must not break at 320px. Touch targets should be at least 44px.

## Performance and accessibility

Lighthouse performance score must be 85 or higher on mobile for marketing pages. Images must be compressed and lazy loaded below the fold. All images need alt text. Color contrast must meet WCAG AA. Keyboard navigation must reach every interactive element. Page titles and meta descriptions are required on public pages.

## Release steps

Releases happen Tuesday to Thursday, never on Friday afternoon. The release manager creates a database backup, tags the release in Git, deploys to production, and runs smoke tests within 30 minutes. If smoke tests fail, we roll back first and debug after. The client is notified after successful deployment, not before.

## Bug severity

Severity 1 means the site is down or payments fail. Response time is 1 hour during business hours. Severity 2 means a major feature is broken, response within 4 business hours. Severity 3 is minor and is scheduled in the next sprint.
