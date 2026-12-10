# REST and MCP API

Base path: `/api/v1`. Requests are JSON. The service rejects bodies above 12 MiB, assigns an `X-Request-ID`, applies a per-IP in-memory rate limit, and avoids logging image data. Configure a reverse proxy for HTTPS in deployment.

## `GET /health`

Returns `{"status":"ok"}` and a request ID. Health is unauthenticated.

## `POST /analyze-image`

Request:

```json
{
  "image_data": "data:image/jpeg;base64,...",
  "mime_type": "image/jpeg",
  "language": "fa",
  "region": {"x": 0.2, "y": 0.2, "width": 0.4, "height": 0.4}
}
```

`region` is optional and represents a user-selected normalized crop. Response contains `scene_summary`, `main_object`, and `detected_components`. Model-generated component boxes must be `null` unless supplied by a verified vision detector. The current backend has no pixel-level detector and will not produce model-invented boxes.

## `POST /explain-component`

Accepts `component_name`, `question`, optional image data, and `language`. Returns `answer`, `visible_evidence`, `inference_status`, and `uncertainty_notes`.

## `POST /ask-question`

Accepts `question`, optional `context`, optional image data, and `language`. Returns `answer` and `uncertainty_notes`.

## `GET /scan-history`

Returns an empty list in this privacy-first MVP. The iOS app keeps metadata-only history locally; image bytes are not retained by the service.

## Authentication

Set `VISIONAR_API_TOKEN` to require `Authorization: Bearer <token>` on all API routes other than health. By default the server binds to loopback. A non-loopback bind without a token is rejected. This static token is suitable only for development or a controlled service-to-service deployment; production mobile distribution needs per-user auth and short-lived credentials.

## MCP tools

The independent MCP server exposes `analyze_image`, `identify_object`, `explain_component`, `ask_about_object`, and `compare_detected_components`. Tools accept only image/context data explicitly passed by the ChatGPT host. Image-analysis tool results may include a `ui://` widget resource when the host supports MCP Apps UI.
