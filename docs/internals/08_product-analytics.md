# Diagnostic data

The server keeps diagnostic logs and spans on the environment host. Browser traces go through the authenticated server route into the same local trace file. The browser waits for the host to advertise local-only ingestion. Older servers can forward browser traces to a collector.

Agent feedback stays in the host database. Conversation excerpts require the user's approval and pass through the same scrubbing as the report preview.
