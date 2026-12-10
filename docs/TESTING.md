# Testing and known limits

## Automated checks in this source snapshot

- Python standard-library unit and contract tests: `cd services/api && python3 -m unittest discover -s tests -v`.
- API health and no-key error behavior can be checked locally without OpenAI credentials.
- MCP protocol compatibility should be checked with MCP Inspector after installing the official SDK and starting the service.

The executable suite currently has 13 Python unit and in-process HTTP contract tests. It covers image input and region validation, schema nullability, rejection of model-generated coordinates, answer-schema validation, Responses API storage configuration, request IDs, token enforcement, rate limiting, and missing-key errors. It does not open a local TCP listener in this sandbox.

## Release test matrix

| Area | Required checks | Status here |
|---|---|---|
| API and schemas | Unit validation, route/auth/error contracts, Responses API structured-output smoke test with a development key | Unit/contract checks pass; live provider call unavailable |
| MCP tools | `tools/list`, valid/invalid tool inputs, file MIME/size/redirect checks, output schema, and resource metadata | Source compiles; install the pinned SDK and run MCP Inspector |
| Vision pipeline | Golden images for object categories, diagrams, occlusion, blur, low light, and backgrounds; compare detector boxes to labeled regions | No dedicated detector or golden image set is included; component coordinates remain null |
| iOS UI and permissions | Fresh install, permission allow/deny/revoke, photo picker, upload only after explicit action, Persian RTL, English, history deletion | Swift syntax parsed; full Xcode and simulator unavailable |
| AR tracking | Device motion, plane/feature-point hit test, anchor stability, interruption/recovery, unsupported-device fallback | ARKit source present; no iOS SDK or physical device available |
| Network and privacy | Offline/retry, large image rejection, API token failures, no frame streaming, no image persistence, retention settings | Request contracts covered; no live network/provider environment |
| Performance | Frame classification cadence, memory, startup latency, battery/thermal behavior, API latency | Requires simulator/device and deployed services |
| Android | CameraX lifecycle, ML Kit/custom-model output, ARCore availability, image targets, permission and offline cases | Native Android client is not implemented |

Before release, collect consented test images with human-verified labels and add model-specific CV metrics. Do not use model-generated component coordinates as golden labels.

## Not validated in this environment

- iOS compile, simulator, camera permission, Photos picker, ARKit point anchors, and physical-device performance: full Xcode/iOS SDK are absent.
- Android build and ARCore: Android SDK/Gradle are absent and native Android implementation is not included.
- Live OpenAI analysis: no API key or network-enabled integration environment was available.
- ChatGPT app registration and actual widget rendering: requires a deployed HTTPS MCP endpoint and ChatGPT-side connection.
- Full iOS compile and simulator/device exercise: Xcode is not installed; `xcodebuild` cannot find the iOS SDK.

## Current functional boundary

The iOS live preview uses ARKit world tracking; the user can place a spatial anchor on an ARKit feature point or detected plane. General-purpose Vision classification returns labels, not arbitrary component boxes. There is no custom model for engine part detection, and the app does not claim semantic component anchors or persist anchors across scans.
