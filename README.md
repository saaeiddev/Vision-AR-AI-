# VisionAR AI

**AI-powered visual understanding with an augmented-reality mobile experience and a ChatGPT companion.**

VisionAR AI is an iOS-first MVP that combines on-device visual classification, an ARKit camera experience, an API-backed multimodal analysis service, and a separately deployable MCP integration for ChatGPT.

> **Project status:** Early MVP / active development. This repository is not a production release. Automatic semantic localization of arbitrary object components is not implemented yet, and native iOS AR behavior has not been validated on a physical device.

## What is included

| Area | Current implementation | Status |
|---|---|---|
| iOS app | SwiftUI, ARKit camera experience, user-selected AR points, Vision classification, photo selection, API-backed analysis, scan history, Persian/English labels | Source included; device validation pending |
| API | Python HTTP service, request validation, OpenAI Responses API integration, structured response contract | Source and contract tests included |
| ChatGPT companion | Separate MCP server and MCP Apps widget | Source included; live ChatGPT connection not verified |
| Shared contracts | OpenAPI schema and shared API definitions | Included |
| Android | Architecture notes only; native Android app is not part of this snapshot | Not implemented |

### Important capability boundaries

- The current AR marker is placed at a point selected by the user. Automatic semantic detection and localization of individual engine parts or arbitrary object components is **not** implemented.
- The iOS app includes ARKit tracking code, but this snapshot has not been built with Xcode or tested on a physical iPhone.
- The ChatGPT widget can analyze only files or images explicitly supplied by the ChatGPT host. It does not have direct access to a phone's live camera, ARKit, or ARCore.
- Android native implementation is not included.
- OpenAI API requests are initiated for analysis; `store: false` is used where configured, but this alone should not be interpreted as a guarantee that all forms of data retention are disabled. Review OpenAI's current data controls and your deployment configuration.

## Repository structure

```text
apps/
  ios/                    SwiftUI, ARKit and Vision iOS project
  android/                Android implementation status and notes
services/
  api/                    Python API and API contract tests
  mcp-server/             MCP server and ChatGPT widget
packages/
  shared-types/           OpenAPI contract
infrastructure/           Docker Compose configuration
docs/                     Architecture, API, privacy, testing and references
.env.example              Environment variable template
```

## Requirements

- Python 3.9+ for the API service
- Python 3.11+ for the MCP server
- Xcode 16+ and an iOS SDK for building the iOS app
- An OpenAI API key for live AI analysis
- Docker (optional) for container-based local deployment

## Run the API locally

From the repository root:

```bash
cd services/api
OPENAI_API_KEY="your-server-side-api-key" python3 server.py
```

The service defaults to `127.0.0.1:8787`.

Health check:

```bash
curl http://127.0.0.1:8787/api/v1/health
```

Set `VISIONAR_API_TOKEN` before exposing the API beyond loopback. Keep API credentials on the server; never embed an OpenAI API key in the iOS app, widget, or other client-side code.

See [API documentation](docs/API.md) for request and response contracts.

## Run the MCP server

The MCP service is separate from the REST API:

```bash
cd services/mcp-server
python3.11 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt

VISIONAR_API_URL="http://127.0.0.1:8787" \
VISIONAR_API_TOKEN="your-api-token" \
python server.py
```

For a ChatGPT connection, deploy the MCP endpoint over HTTPS and configure the supported ChatGPT app integration with that endpoint. Review `.env.example` and the deployment guidance in the documentation before exposing the service publicly.

## Open the iOS project

Open `apps/ios/VisionAR.xcodeproj` in Xcode 16 or newer.

Configure `VISIONAR_API_URL` to point to an API endpoint reachable from the simulator or device. A physical-device test requires a reachable network endpoint and the appropriate camera permission. The app does not ship with an OpenAI API key.

## Docker

The repository includes a Docker Compose configuration. Configure the environment variables first, then run:

```bash
cp .env.example .env
# Edit .env and provide the required values.
docker compose --env-file .env -f infrastructure/docker-compose.yml up --build
```

Use HTTPS and appropriate authentication before connecting external clients.

## Testing and validation

The source snapshot includes API contract tests:

```bash
cd services/api
python3 -m unittest discover -s tests -v
```

The original development validation reported 13 passing API contract tests, Python syntax checks, JavaScript widget syntax checks, plist linting, and ZIP archive integrity checks.

The following validations remain outstanding:

- Build with Xcode and the iOS SDK
- Run on a physical iPhone and validate camera permissions and ARKit tracking
- Start the MCP service and verify a real ChatGPT connection
- Run Docker Compose in a Docker-enabled environment
- Validate live OpenAI API requests with a configured key
- Implement and test native Android support

Passing contract tests do not imply that the complete mobile or ChatGPT experience has been end-to-end tested.

## Documentation

- [Architecture and implementation status](docs/ARCHITECTURE.md)
- [API reference](docs/API.md)
- [Privacy overview](docs/PRIVACY.md)
- [Privacy policy draft](docs/PRIVACY_POLICY.md)
- [Testing strategy and limitations](docs/TESTING.md)
- [Official platform references](docs/REFERENCES.md)
- [iOS app notes](apps/ios/README.md)
- [Android status](apps/android/README.md)

## Security

- Do not commit `.env`, API keys, access tokens, certificates, provisioning profiles, or private credentials.
- Use `.env.example` as a template only.
- Restrict API and MCP access with authentication, origin/host allowlists, rate limits, and HTTPS in deployed environments.
- Review privacy and data-retention requirements before releasing the application.

## License

No license has been specified yet. All rights remain with the respective rights holders until a license is added to this repository.
