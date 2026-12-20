# Incident response

## Severity levels

- Critical: data breach, payment failure, auth bypass.
- High: service outage, data loss risk.
- Medium: degraded performance, partial failure.
- Low: minor bug, cosmetic issue.

## Response steps

1. Detect and triage.
2. Contain the issue.
3. Communicate with users if needed.
4. Fix and deploy.
5. Review and document.

## Contacts

- Platform administrator.
- Database administrator.
- Payment provider support.

## Rollback

- Revert deployment.
- Restore database from backup if needed.
- Rotate secrets if exposed.
