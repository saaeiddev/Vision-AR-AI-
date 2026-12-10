# VisionAR AI privacy notice

**MVP notice — 10 December 2026**

VisionAR AI analyzes images and answers questions about visible objects. This notice describes the current MVP source and its default behavior. Before public release, the publisher should add its legal name, contact address, hosting providers, and any region-specific notices.

## Camera and photos

The iOS app requests camera permission when the Live Scanner is opened. ARKit and Apple Vision process the live camera locally to track the device and classify each sampled frame. The app does not continuously upload the live video stream.

If you tap a region in the scanner or choose a gallery image, the app shows an Analyze action. After you start analysis, the app prepares and sends the selected image or user-selected crop to the VisionAR API. If you attach an image to a question, it is sent only after you submit that question. You can use on-device scanning without sending a still image to the cloud.

## What the VisionAR service processes

The VisionAR API temporarily processes the submitted image and question to produce an answer. It does not write image bytes or scan results to persistent storage. The API returns a request ID and does not log request bodies. Its development HTTP log records the client IP and HTTP method; production reverse-proxy logs must be configured with the same privacy limits.

The API sends the submitted image and prompt to the OpenAI Responses API for analysis. VisionAR sets `store: false` on each request so the generated response is not stored for later API retrieval. This does not disable all provider retention: standard abuse monitoring and image-safety handling follow the current OpenAI account and data-control settings. Review [OpenAI data controls](https://developers.openai.com/api/docs/guides/your-data) before deployment.

## ChatGPT companion

The ChatGPT integration receives only images or file references explicitly supplied by the ChatGPT host in a tool call. Its MCP service downloads the temporary file into memory, forwards it to the VisionAR API, and does not retain the image. The ChatGPT host and its file library are governed by the user's ChatGPT account settings and policies. The widget itself has no access to a phone's live camera, ARKit, or ARCore sensors.

## Data saved on your device

- Scan history stores the recognized name, short summary, confidence estimate, and date locally. It does not save the image. Use **Clear history** in the History tab to remove it.
- The API URL and language preference are stored in app preferences.
- An API access token, if you enter one, is stored in the iOS Keychain. The OpenAI API key belongs on the service and is never included in the app.

Uninstalling the app removes its local scan history and preferences. The MVP has no VisionAR account system and no cloud scan history.

## Security and retention

Production deployments must use HTTPS, a protected API/MCP endpoint, rate limits, secrets management, and a reverse proxy that does not log image payloads or authorization headers. The API's in-memory rate-limit buckets expire after one minute. The publisher must document its hosting provider's operational logs and retention before public release.

## Contact

Publisher and privacy contact: **[publisher contact required before public release]**
