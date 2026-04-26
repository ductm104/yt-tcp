# YT TCP

A small Chrome-compatible extension for YouTube transcript extraction.

It works on `youtube.com/watch` pages, reads available caption tracks, and shows the transcript in the popup so you can copy it directly.

## Features

- works only on YouTube watch pages
- detects available caption tracks, including auto-generated tracks when YouTube exposes them
- supports two output modes:
  - pure text
  - text with timestamps
- groups raw caption segments into larger readable chunks instead of SRT-style fragments
- no build step required

## Project Structure

- [manifest.json](./manifest.json): Manifest V3 extension entrypoint
- [page-bridge.js](./page-bridge.js): runs in the page context to read YouTube player state
- [content.js](./content.js): content-script bridge for page state and first-party fetches
- [background.js](./background.js): transcript fetching, parsing, chunking, and formatting
- [popup.html](./popup.html), [popup.css](./popup.css), [popup.js](./popup.js): popup UI
- [design.md](./design.md): implementation notes and original design direction

## Local Install

There is no compile step.

1. Open `chrome://extensions`
2. Enable `Developer mode`
3. Click `Load unpacked`
4. Select this repository folder
5. Open a YouTube video page with captions
6. Click the extension icon

After making code changes:

1. Go back to `chrome://extensions`
2. Click `Reload` on the extension card
3. Refresh the YouTube tab if needed

## GitHub Distribution

If you only want to distribute through GitHub, the simplest flow is:

1. Push this repository to GitHub
2. Create a release
3. Attach a zip of the extension files
4. Tell users to download the zip, extract it, and load the folder with `Load unpacked`

Users cannot install a normal GitHub zip directly as a Chrome Web Store extension. They still need to load the extracted folder manually.

## Packaging A Release Zip

This repo includes a helper script:

```bash
./scripts/package-release.sh
```

It creates a versioned zip inside `dist/`, for example:

```text
dist/yt-tcp-v0.1.0.zip
```

The zip only contains the extension files needed for installation.

## Creating A GitHub Release

Recommended manual flow:

1. Commit your changes
2. Create a git tag, for example `v0.1.0`
3. Push the branch and tag
4. Run `./scripts/package-release.sh`
5. On GitHub, open the repository
6. Go to `Releases`
7. Click `Draft a new release`
8. Choose the tag
9. Upload the generated zip from `dist/`
10. Publish the release

Suggested release title:

```text
YT TCP v0.1.0
```

Suggested release notes:

- initial GitHub release
- load unpacked Chrome extension for copying YouTube transcripts
- supports plain and timestamped transcript output

## Versioning

When you ship a new version:

1. Update `"version"` in [manifest.json](./manifest.json)
2. Commit the change
3. Create a matching git tag like `v0.1.1`
4. Generate a new release zip
5. Publish a new GitHub release

Keeping the manifest version and git tag aligned avoids confusion.

## Notes

- The extension depends on YouTube’s current page and caption response formats, so future YouTube changes may require code updates.
- This repository is intended for direct GitHub distribution, not Chrome Web Store publishing.
