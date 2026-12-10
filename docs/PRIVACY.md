# Privacy and deployment

See the user-facing [MVP privacy notice](PRIVACY_POLICY.md).

- Camera access is requested in the iOS app only when the user enters the scanner.
- The mobile client performs lightweight classification locally. It does not upload each video frame.
- A still image or selected crop is uploaded only after the user starts analysis or asks a question with an image.
- The API does not write uploaded image bytes to disk or log request bodies. Temporary request memory is released after processing.
- Responses API requests set `store: false`, which disables application-state storage/retrieval for the generated response. Provider abuse-monitoring retention and image safety handling still follow the OpenAI API account's current data controls; this setting is not a zero-retention guarantee.
- The backend does not persist scans. The iOS history is metadata-only and can be cleared in the app.
- Store `OPENAI_API_KEY` and any service token on the server. Never place the OpenAI key in the app bundle.
- Use HTTPS, request-size limits, a reverse proxy, authentication, rate limiting, secret rotation, and a retention policy before public deployment.

The local API token is not an end-user identity system. Before App Store/Play Store distribution, replace it with a user authentication system that issues scoped, expiring access tokens and add account-level deletion/export controls.
