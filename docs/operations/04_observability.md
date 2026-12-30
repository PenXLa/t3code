# Observability

## Local traces and event-loop stalls

Choose the server's state directory first. Local traces are always on. Stdout is ephemeral
except for SSH launches (`~/.t3/ssh-launch/<state>/server.log`).

| Server                      | State directory                        |
| --------------------------- | -------------------------------------- |
| Linked worktree             | `$PWD/.t3/userdata` from the repo root |
| Plain dev                   | `$HOME/.t3/dev`                        |
| Production or explicit home | `<home>/userdata`                      |

To summarize a linked worktree offline, even if the server is stalled, run

```sh
T3CODE_TRACE_FILE="$PWD/.t3/userdata/logs/server.trace.ndjson" t3 trace summary --since 30m --limit 40
```

- Stalls over two seconds produce `server.eventLoop.stall` spans and `event-loop-stalls.ndjson`
  beside the trace. For SQLite, check `db.connection` and subtract `db.lock_wait_ms` (queue time).
- At Info or above with timing enabled, local traces and Diagnostics sample about 1/256 of
  successful, event-free routine spans under 10 ms. This biases counts and averages for SQLite,
  routine workflow spans and `routineSpan` operations. Use `T3CODE_TRACE_MIN_LEVEL=Debug` for full
  traces.
- Metrics stay in-process. Logs emitted inside an active span become span events.
