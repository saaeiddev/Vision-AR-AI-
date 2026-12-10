Warning: truncated output (original token count: 4188)
Total output lines: 361

"""VisionAR MCP Apps companion, built from OpenAI's Python MCP quickstart pattern."""

import asyncio
import base64
import hmac
import json
import os
import socket
from contextlib import asynccontextmanager
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlparse
from urllib.request import HTTPRedirectHandler, Request, build_opener, urlopen

import uvicorn
from mcp import types
from mcp.server.lowlevel import Server
from mcp.server.lowlevel.helper_types import ReadResourceContents
from mcp.server.streamable_http_manager import StreamableHTTPSessionManager
from mcp.server.transport_security import TransportSecuritySettings
from starlette.applications import Starlette
from starlette.middleware.cors import CORSMiddleware
from starlette.responses import PlainTextResponse
from starlette.routing import Route


ROOT = Path(__file__).resolve().parent
WIDGET_PATH = ROOT / "public" / "visionar-widget.html"
RESOURCE_URI = "ui://widget/visionar/v1.html"
MIME_TYPE = "text/html;profile=mcp-app"
API_URL = os.getenv("VISIONAR_API_URL", "http://127.0.0.1:8787").rstrip("/")
API_TOKEN = os.getenv("VISIONAR_API_TOKEN", "")
MCP_TOKEN = os.getenv("VISIONAR_MCP_TOKEN", "")
MAX_FILE_BYTES = 8 * 1024 * 1024
SUPPORTED_MIMES = {"image/jpeg", "image/png", "image/webp", "image/gif"}

FILE_DEF = {
    "type": "object",
    "properties": {
        "download_url": {"type": "string", "format": "uri"},
        "file_id": {"type": "string"},
        "mime_type": {"type": "string"},
        "file_name": {"type": "string"},
    },
    "required": ["download_url", "file_id"],
    "additionalProperties": False,
}


def _input_schema(properties, required):
    return {
        "type": "object",
        "$defs": {"OpenAIFile": FILE_DEF},
        "properties": properties,
        "required": required,
        "additionalProperties": False,
    }


def _file_property(required=False):
    return {"file": {"$ref": "#/$defs/OpenAIFile"}}


def _file_params_meta(res…3188 tokens truncated…WED_ORIGINS", "http://localhost:6274,http://127.0.0.1:6274").split(",") if item.strip()]
    sessions = StreamableHTTPSessionManager(
        app=server,
        json_response=True,
        stateless=True,
        security_settings=TransportSecuritySettings(allowed_hosts=host_list, allowed_origins=origins),
    )

    @asynccontextmanager
    async def lifespan(app):
        async with sessions.run():
            yield

    async def home(request):
        return PlainTextResponse("VisionAR MCP server")

    class McpEndpoint:
        async def __call__(self, scope, receive, send):
            if MCP_TOKEN and scope.get("method") != "OPTIONS":
                headers = dict(scope.get("headers", []))
                expected = ("Bearer " + MCP_TOKEN).encode("ascii")
                if not hmac.compare_digest(headers.get(b"authorization", b""), expected):
                    await send({"type": "http.response.start", "status": 401, "headers": [(b"content-type", b"text/plain; charset=utf-8")]})
                    await send({"type": "http.response.body", "body": b"Unauthorized"})
                    return
            await sessions.handle_request(scope, receive, send)

    app = Starlette(
        lifespan=lifespan,
        routes=[
            Route("/", home),
            Route("/mcp", McpEndpoint(), methods=["GET", "POST", "DELETE"]),
        ],
    )
    return CORSMiddleware(
        app,
        allow_origins=origins,
        allow_methods=["GET", "POST", "DELETE", "OPTIONS"],
        allow_headers=["Authorization", "Content-Type", "Mcp-Session-Id", "Mcp-Protocol-Version"],
        expose_headers=["Mcp-Session-Id"],
    )


app = create_app()


if __name__ == "__main__":
    host = os.getenv("VISIONAR_MCP_HOST", "127.0.0.1")
    if host not in ("127.0.0.1", "localhost", "::1") and not MCP_TOKEN:
        raise SystemExit("Refusing non-loopback MCP bind without VISIONAR_MCP_TOKEN")
    uvicorn.run(app, host=host, port=int(os.getenv("VISIONAR_MCP_PORT", "8788")))
