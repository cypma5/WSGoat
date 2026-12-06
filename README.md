# WebSocket GOAT

<img width="1254" height="1254" alt="2f008f22-1dd9-4326-b1e5-ac521bba8562" src="https://github.com/user-attachments/assets/26fad721-b0e4-48fb-b428-cde645017601" />


A deliberately vulnerable, Dockerized WebSocket application designed for learning and practicing WebSocket security testing in a controlled environment.

The lab implements a realistic web application with authentication, private messaging, user profiles, and multiple WebSocket endpoints. Each feature provides an opportunity to study how WebSocket-specific vulnerabilities arise when authentication, authorization, and application-level security controls are incorrectly implemented.

## Start


```bash
services:
  db:
    image: postgres:17-alpine
    environment:
      POSTGRES_USER: wsgoat
      POSTGRES_PASSWORD: wsgoat
      POSTGRES_DB: wsgoat
    volumes:
      - postgres_data:/var/lib/postgresql/data
      # Ключевая строка: монтируем init.sql в директорию автоматической инициализации
      - ./db/init.sql:/docker-entrypoint-initdb.d/01-init.sql:ro
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U wsgoat -d wsgoat"]
      interval: 5s
      timeout: 5s
      retries: 10
    networks:
      - wsgoat_net

  wsgoat:
    image: cypma5/wsgoat:1.0.0
    container_name: wsgoat
    restart: unless-stopped
    ports:
      - "3000:3000"
    depends_on:
      db:
        condition: service_healthy
    environment:
      - PGHOST=db
      - PGPORT=5432
      - PGUSER=wsgoat
      - PGPASSWORD=wsgoat
      - PGDATABASE=wsgoat
      - DATABASE_URL=postgres://wsgoat:wsgoat@db:5432/wsgoat
    networks:
      - wsgoat_net

volumes:
  postgres_data:

networks:
  wsgoat_net:
    driver: bridge

```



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

## Guide
I wrote a [walkthough](https://blog.oussmess.me/posts/websockets-for-bug-hunters/) of the bugs present in the lab, and it will be updated regularily.

I also encourage you to watch this [talk](https://www.youtube.com/watch?v=bMFP71UAbPo) from OWASP

and this [video](https://www.youtube.com/watch?v=97gPr9FdXzE) from BBRE

## References
https://websocket.org/guides/authentication/

https://christian-schneider.net/blog/cross-site-websocket-hijacking/
