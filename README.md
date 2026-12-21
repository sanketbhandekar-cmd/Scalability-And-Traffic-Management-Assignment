# Scalability & Traffic Management

Simple HTTP reverse proxy in Node.js (built-in `http` module only, no dependencies) that sits in front of two backend servers and handles:

- **Round-robin load balancing** (`pickBackend()`): rotates requests between `http://localhost:4001` and `http://localhost:4002`, starting with `4001`.
- **Token bucket rate limiting** (`isAllowed(clientId)`): 5 tokens per client (starts full, max 5), refills at 1 token/second. Requests over the limit get HTTP `429` (`{"error":"rate_limit_exceeded"}`) and are not forwarded.

## Files

- `backend.js` - sample backend server (returns JSON with its port and timestamp; also has `/health`)
- `proxy.js` - reverse proxy with `pickBackend()` and `isAllowed(clientId)`
- `test.sh` - quick script to verify both round-robin routing and rate limiting

## Prerequisites

- Node.js
- `curl` (and bash, if running `test.sh`)

## Running Locally

Open three terminals in this folder.

Terminal 1 (backend 1):
```bash
PORT=4001 node backend.js
```

Terminal 2 (backend 2):
```bash
PORT=4002 node backend.js
```

Terminal 3 (proxy):
```bash
node proxy.js
```

The proxy listens on `http://localhost:3000`.

## Testing

In a fourth terminal, run the test script:

```bash
chmod +x test.sh
./test.sh
```

Or run the `curl` commands directly:

```bash
# Send 8 quick requests from the same client
for i in $(seq 1 8); do
  curl -s -w " [HTTP %{http_code}]\n" http://localhost:3000/
done

# Wait a bit over 1 second and send one more to confirm token refill
sleep 1.2
curl -s -w " [HTTP %{http_code}]\n" http://localhost:3000/
```

Expected behavior:
- Requests 1 to 5 return `200`, alternating between ports `4001` and `4002` (`4001, 4002, 4001, 4002, 4001`).
- Requests 6 to 8 return `429` with `{"error":"rate_limit_exceeded"}` and do not show up in the backend logs.
- Request 9 (after waiting 1.2s) returns `200` from port `4002`.

Wait at least 5 seconds before running the test again so the bucket refills back to 5 tokens.
