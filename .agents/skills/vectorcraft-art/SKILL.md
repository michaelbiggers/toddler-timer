---
name: vectorcraft-art
description: Create batches of original cartoon pictures or backgrounds for Toddler Timer using the VectorCraft connector. Use when given one or more artwork concepts that each need an editable VectorCraft project and a PNG preview.
---

# VectorCraft artwork for Toddler Timer

## Check the connector

Before drawing, discover the VectorCraft MCP tools and call a read-only tool such as `command_list`. Verify that the connector exposes a way to author or import editable artwork, save a native project, and export PNG. If VectorCraft is configured but its tools are absent in the session, you may probe and use the same configured MCP server over stdio. Use its configured command, arguments, and transport. A CLI help response or a plugin catalog listing does not establish that the MCP server works.

If the connector is unavailable or cannot perform a required operation, stop the affected work and report the failure. Never switch to computer use, app UI automation, a standalone rendering command, or another generation provider. Report what you checked, the observed error, which deliverables are blocked, and the specific fix supported by the evidence.

- **Missing or disabled server.** Ask the user to add or enable the VectorCraft MCP server in Codex, then reload the session. The server name can vary. Check configured MCP servers before concluding it is missing.
- **Executable missing or fails to launch.** Identify the failing executable or argument. Ask the user to install or update the VectorCraft CLI and correct the configured command or arguments.
- **Connection refused or timed out.** Report the configured endpoint and give the user the applicable commands under “Start the local control server.” Distinguish a sandbox denial from an unreachable app.
- **Permission or capability missing.** Identify the denied path or missing operation. Ask the user to authorize the relevant workspace path or update or reconnect VectorCraft. Use temporary import files only in a directory the connector can read.

### Start the local control server

When the configured VectorCraft MCP endpoint is `127.0.0.1:7979` and the connection is refused, give the user these macOS steps in the reply. For a different installation or port, verify the app path and configured endpoint and adapt the commands.

1. Save any open VectorCraft documents and quit VectorCraft with **Command-Q** if it is running.
2. Run this in Terminal to start VectorCraft with the control server enabled. Keep the Terminal window and the app open while using the connector.

   ```bash
   "/Applications/VectorCraft.app/Contents/MacOS/VectorCraft" --control 7979
   ```

3. Open a second Terminal window and check for the listener.

   ```bash
   /usr/sbin/lsof -nP -iTCP:7979 -sTCP:LISTEN
   ```

   Expect a VectorCraft process listening on `127.0.0.1:7979`. If there is no output after the app finishes opening, check the first Terminal window for a startup error. If another process owns the port, identify it from the output before deciding whether to free the port or change both the launch port and the MCP `--connect` setting.
4. Reload the Codex session and retry `$vectorcraft-art`. Verify the connection with a read-only MCP call before generating artwork.

## Make the artwork

Treat each concept as one illustration with two deliverables. Infer picture or background from the concept where clear. Use a shared lowercase, hyphenated basename ending in `-portrait` for a picture or `-background` for a scene. Preserve existing artwork unless the user asked to revise it.

Review `art/images/dog-portrait.png` and `art/images/fall-background.png` for the house style. Use original, lighthearted cartoon art with rounded forms, expressive faces, and a warm palette. Match the existing sizing unless the request specifies otherwise.

- **Picture.** Export at 1024 × 1024. Keep the face or main feature centered with room for the timer's circular crop. Check that the subject stays readable as it is progressively revealed.
- **Background.** Export at 1600 × 1920. Fill the canvas and keep the center visually quiet behind the timer. Keep important detail away from edges that may crop on iPhone or iPad.

Build editable vector objects through MCP. If authoring temporary SVG for import, open it through VectorCraft MCP and keep the named shapes and groups editable in the resulting project. Save `art/src/<basename>.vectorcraft`, reopen it through MCP, and export `art/images/<basename>.png` from that saved project. Keep intermediate files outside the deliverable folders.

For each concept, verify that both files exist, the project reopens, and the PNG renders at the expected dimensions. Inspect the PNG for crop and visual fit. Report the matching source and preview paths for every completed concept and the cause of any incomplete pair.
