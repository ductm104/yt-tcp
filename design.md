# goal

- build a Chromium extension for YouTube only
- if a YouTube video has captions or translatable captions, allow the user to download them by language
- keep the default track first in the UI
- support two output modes:
  - pure text
  - text with timestamps
- support two formatting modes:
  - raw
  - cleaned

# non-goals

- no native binary dependency such as `yt-dlp`
- no backend service unless a later requirement forces one
- no support for non-YouTube sites

# technical direction

- use `manifest_version: 3`
- keep dependencies minimal and prefer direct integration with YouTube caption data
- do not rely on a native app, local server, or external API
- prefer extracting caption metadata from YouTube page data or caption endpoints
- treat transcript-panel DOM scraping as fallback only, not the primary data source

# extension architecture

## content script

- run only on `https://www.youtube.com/*`
- detect whether the current page is a watch page
- extract stable video context:
  - `videoId`
  - video title
  - available caption tracks
  - default caption track
  - whether translation targets are available
- notify the extension when page navigation changes inside YouTube SPA routing

## popup

- show current video status
- list available languages with default track first
- expose export options:
  - output: `plain text` or `timestamps`
  - formatting: `raw` or `cleaned`
- show clear failure states:
  - no captions
  - captions unavailable for this video
  - failed to fetch caption track

## service worker

- coordinate data fetch and download requests
- fetch caption track data for the selected language
- apply formatting and filename generation
- trigger file download through `chrome.downloads`

# permissions

- keep permissions minimal
- required permissions:
  - `downloads`
- required host permissions:
  - `https://www.youtube.com/*`
  - `https://*.youtube.com/*` only if needed by the chosen caption endpoint
- avoid broad permissions such as `<all_urls>`

# data source strategy

## primary approach

- use caption metadata exposed by YouTube page state where possible
- fetch the selected caption track directly from the corresponding caption endpoint
- support both:
  - manually created captions
  - auto-generated captions

## translation support

- if YouTube exposes translation targets for a source caption track, allow selecting those languages
- translated tracks should be requested from the source track rather than assumed to exist independently

## fallback approach

- if page-state extraction fails, allow a guarded fallback based on transcript-related page data or DOM inspection
- keep fallback isolated so the main implementation does not depend on brittle selectors

# page support

- must support standard watch pages
- should explicitly test:
  - regular videos
  - auto-captioned videos
  - manually captioned videos
  - translated caption flows
  - shorts opened in a watch-page-like context
- handle and report unsupported or failing cases:
  - live streams
  - premieres
  - age-restricted videos
  - region-blocked videos
  - videos with no captions

# output model

## raw mode

- preserve the caption segments as closely as possible
- minimal normalization only:
  - trim whitespace
  - normalize line endings
  - avoid empty lines caused by malformed segments

## cleaned mode

- transform raw segments into more readable paragraphs
- keep raw and cleaned processing paths separate so formatting bugs are easier to debug

## timestamp mode

- include start time for each segment or merged paragraph
- use a simple stable format such as `HH:MM:SS`

## plain text mode

- output only spoken text after the chosen formatting pass

# caption cleaning heuristics

- normalize repeated whitespace
- remove exact duplicate adjacent caption fragments
- merge nearby segments when the pause is below a configurable threshold
- break paragraphs on:
  - long pauses
  - strong sentence-ending punctuation
  - max paragraph length
  - max paragraph duration
- preserve ordering and avoid aggressive rewriting
- prefer deterministic rules over opaque NLP-heavy post-processing

# filename strategy

- default pattern:
  - `<video-title>.<language>.<mode>.txt`
- sanitize illegal filename characters
- keep names stable and predictable

# implementation notes

- YouTube is an SPA, so navigation changes without full page reload must be handled
- caption metadata and endpoints may change over time, so isolate YouTube-specific parsing into one module
- keep fetch, parse, format, and download logic separated for easier maintenance and testing
- avoid large libraries unless they solve a concrete problem that is hard to implement locally

# testing strategy

- unit test:
  - caption segment normalization
  - deduplication
  - paragraph merge and split heuristics
  - timestamp formatting
  - filename sanitization
- manual test:
  - manual captions
  - auto captions
  - translated captions
  - no-caption video
  - broken or blocked fetch path

# initial milestone

- scaffold MV3 extension
- detect current watch page and extract caption tracks
- list tracks in popup
- download raw plain-text transcript for one selected track

# follow-up milestone

- add translated caption selection
- add timestamp export
- add cleaned formatting mode
- harden failure handling across different YouTube page states
