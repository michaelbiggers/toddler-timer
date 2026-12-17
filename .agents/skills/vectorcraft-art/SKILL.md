---
name: vectorcraft-art
description: Create original Toddler Timer portraits and backgrounds in VectorCraft, add collection palettes to existing illustrations, and export collection PNGs.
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

Keep one editable project per illustration. Infer picture or background from the concept where clear. Use a shared lowercase, hyphenated basename ending in `-portrait` for a picture or `-background` for a scene. Preserve existing artwork unless the user asked to revise it.

Review `art/images/portraits/dog-portrait.png` and `art/images/backgrounds/fall-background.png` for the house style. Use original, lighthearted cartoon art with rounded forms and expressive faces. Match the existing sizing unless the request specifies otherwise.

- **Picture.** Export at 1024 × 1024. Keep the face or main feature centered with room for the timer's circular crop. Check that the subject stays readable as it is progressively revealed.
- **Background.** Export at 1600 × 1920. Fill the canvas and keep the center visually quiet behind the timer. Keep important detail away from edges that may crop on iPhone or iPad.

Build editable vector objects through MCP. If authoring temporary SVG for import, open it through VectorCraft MCP and keep the named shapes and groups editable in the resulting project.

## Collection palettes

Share paths, layer order, artboard, and crop across collections. Give each collection a named color group in the project. Use matching paint roles across groups, such as `fur-base`, `fur-shadow`, `muzzle`, and `backdrop`. Give independently recolorable parts separate roles even when their current swatches have identical values.

- **Subtle** carries the muted, vintage storybook palette with gentle separation between neighboring tones. Use the existing rendering as the Subtle reference when adding a collection to an illustration.
- **Vivid** uses bolder focal colors and stronger separation between the subject and its surroundings. Choose colors by role. Vivid and future collections may change the subject’s identity colors, including Fox’s fur. Keep the subject recognizable at picker size and preserve meaning-bearing cues such as which traffic light is lit.

## Save and export

Save the project with Subtle visible and the assignments for every collection recoverable from the file. Use `art/src/portraits/` or `art/src/backgrounds/` for the source and the corresponding directory under `art/images/` for exports. Keep intermediate files outside these directories.

Give each new collection export the suffix `--<collection>.png` using the lowercase, hyphenated collection name. For example, `fox-portrait.vectorcraft` supplies both `fox-portrait--subtle.png` and `fox-portrait--vivid.png`. Migrate an existing unsuffixed PNG when its illustration gains a second palette. Check references to that PNG when renaming it.

Reopen the saved project through MCP and export each requested palette from its stored assignments. Verify the PNG dimensions and compare the collections at picker size. Check portraits in the circular crop and backgrounds behind a portrait. The collections should be distinguishable and the subject easy to recognize. Report the source and each rendered path, identifying any export that could not be completed and why.
