# Architecture and implementation status

## Product boundary

VisionAR AI has two separate clients and one analysis backend:

```text
Native iOS app ── HTTPS REST ── VisionAR API ── OpenAI Responses API
ChatGPT host ── HTTPS MCP ── MCP server ── VisionAR API
Android app (planned) ── HTTPS REST ── VisionAR API
```

The API owns secrets, request validation, model prompts, structured response validation, rate limiting, and request IDs. Mobile and ChatGPT code never contains the OpenAI API key. The MCP service forwards user-provided image data only when the host supplies it to a tool call.

## iOS MVP

The iOS application uses SwiftUI for navigation and panels, AVFoundation for the camera feed, Vision for on-device classification, PhotosUI for explicit photo selection, and a REST client for user-initiated cloud analysis. Current live Vision classification provides image-level labels. It does not claim per-component localization for arbitrary objects.

The image-analysis flow lets the user select a crop/region before sending an image. The API response schema permits a nullable normalized bounding box, and the backend prompt explicitly asks the model not to invent coordinates. A marker is only shown at the region chosen by the user or at a location returned by a future verified detector. Screen-space annotations are not presented as persistent world anchors.

## Provider seams

The API defines `ObjectDetectionProvider`, `SegmentationProvider`, `VisualTrackingProvider`, `ImageUnderstandingProvider`, and `ComponentExplanationProvider` contracts in `services/api/providers.py`. The current image-understanding provider uses OpenAI Responses; detection and segmentation are extension points and are not simulated. The iOS app uses Apple Vision for low-latency frame labels and a separate `AnalysisAPIClient` for user-initiated detailed analysis.

## Platform status

| Layer | Status | Notes |
|---|---|---|
| iOS source | MVP implementation | Includes ARKit world tracking and a manually selected point anchor; cannot be built here because full Xcode/iOS SDK are unavailable. |
| iOS real-device AR | Not verified | The point anchor is user-selected; arbitrary component detection and component-specific anchors are not implemented. |
| API | Implemented | Standard library; OpenAI calls require credentials and network access. |
| MCP companion | Source included | Uses the official MCP Python SDK; Python 3.11+ and deployment are required. |
| ChatGPT widget | Source included | Host-rendered UI, no native sensor access. |
| Android | Planned | No Android SDK/Gradle are available here; ARCore implementation is not claimed complete. |

## Risks to resolve before broad release

1. A custom object detection/segmentation model is needed for reliable arbitrary component boxes.
2. Component-level spatial annotations on arbitrary 3D surfaces need a detector/segmentation model and device-level ARKit/ARCore evaluation; the current ARKit marker records only a user-selected point.
3. API user identity, per-user quotas, persistent history, and operational observability need production infrastructure.
4. The MCP endpoint requires HTTPS, authentication policy, allowed-origin/host configuration, and validation in the target ChatGPT client.
5. iOS physical-device permission, thermal/battery, offline, and localization checks are still required.
