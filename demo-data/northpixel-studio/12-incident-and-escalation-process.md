# Incident and Escalation Process

Owner: Engineering Lead. Last updated: 10 December 2026.

## What counts as an incident

An incident is a production outage, broken checkout or payments, data loss, a security breach, or a critical bug affecting many users. A single user reporting a minor visual issue is a support ticket, not an incident.

## First response

The person who discovers the incident posts in #incidents with the site name, symptoms, start time, and a screenshot or error message. The on-call engineer acknowledges within 15 minutes during business hours. Severity 1 incidents get a dedicated incident lead. The first goal is to restore service, usually by rollback, before finding the root cause.

## Communication

The project manager informs the client within 1 hour for severity 1 incidents, with what happened, current status, and the next update time. Updates go out every 2 hours until resolution. We never blame individuals in client communication. Internal discussion stays in #incidents so the timeline is preserved.

## Escalation path

Level 1 is the on-call engineer. Level 2 is the engineering lead, engaged if the incident is not resolved in 2 hours. Level 3 is the owner, engaged for data loss, security breaches, payment outages longer than 4 hours, or any incident with legal risk. Security breaches also trigger immediate password rotation and access review.

## After the incident

A postmortem is written within 3 business days. It covers timeline, root cause, impact, and action items with owners and deadlines. Postmortems are blameless. Action items are tracked in Linear and reviewed in the weekly engineering meeting until closed. Repeat incidents of the same cause are treated as a process failure, not bad luck.
