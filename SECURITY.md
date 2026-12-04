# Security

## Intended deployment

Planning Poker is designed to run **inside a trusted network**, such as an office LAN or a team VPN, for the length of a meeting. By design:

- There are **no user accounts or passwords**. Anyone who can reach the server and has a table link can join that table, and the home page lists recent tables.
- When a table isn't locked, **anyone at it can reveal, reset or remove seats**. The facilitator lock is a coordination tool, not access control.
- The app runs in Rails' **development environment**, which allows any host name and any WebSocket origin so teammates can connect by IP. Development mode also shows detailed error pages.

**Do not expose it to the public internet** as-is. If you need remote access, put it behind a VPN or behind a reverse proxy with authentication (for example, basic auth or an SSO proxy).

## What we do protect

- Other people's votes are never sent to your browser before the reveal; the hiding happens on the server, not with CSS.
- Seat cookies are signed and `HttpOnly`.
- All user input is escaped when rendered, and every state-changing request requires a CSRF token.

## Reporting a vulnerability

Please **don't open a public issue** for security problems. Use GitHub's **[private vulnerability reporting](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing-information-about-vulnerabilities/privately-reporting-a-security-vulnerability)** on this repository (*Security → Report a vulnerability*).

Please include steps to reproduce and the affected version or commit. We'll acknowledge the report as soon as we can and keep you updated on the fix.
