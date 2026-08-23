# Private WebSocket Chat

A Dockerized private WebSocket chat application.

## Architecture

Browser
  |
  | HTTP login / chat-code lookup
  v
Node.js + Express
  |
  +---- PostgreSQL
  |
  +---- WebSocket server

Authentication uses an HTTP-only JWT cookie.

A chat is represented by a UUID conversation in PostgreSQL. The WebSocket
upgrade is accepted only when:

1. The request has a valid authentication cookie.
2. The requested conversation exists.
3. The authenticated user is one of the two participants.

Messages are persisted before being broadcast, and broadcasts are restricted
to WebSocket clients belonging to that exact conversation.

## Start

```bash
docker compose up --build
```

Open:

http://localhost:3000

## Test

Create two accounts in two browser profiles/incognito windows.

Example:

User A:
- register `alice`
- password `password123`

User B:
- register `bob`
- password `password123`

Each account receives an 8-character user code.

Enter Bob's code from Alice's session. Enter Alice's code from Bob's session.
The two clients will join the same conversation.

## Production hardening

Before exposing this publicly:

- Put the application behind HTTPS/WSS.
- Set `COOKIE_SECURE=true`.
- Replace `JWT_SECRET` with a long random secret stored outside source control.
- Add CSRF protection for state-changing HTTP endpoints.
- Add login and registration rate limiting.
- Add message rate limiting.
- Add connection limits.
- Restrict WebSocket `Origin` values.
- Disable public registration if accounts are provisioned elsewhere.
- Use a secrets manager rather than committing database credentials.
- Add database backups.
