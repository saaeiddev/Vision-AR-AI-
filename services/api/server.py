Warning: truncated output (original token count: 5223)
Total output lines: 443

#!/usr/bin/env python3
"""Small, dependency-free VisionAR REST service for local MVP development."""

import base64
import binascii
import hmac
import json
import os
import re
import socket
import threading
import time
import uuid
from collections import defaultdict
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

from providers import ImageUnderstandingProvider


HOST = os.getenv("VISIONAR_HOST", "127.0.0.1")
PORT = int(os.getenv("VISIONAR_PORT", "8787"))
API_TOKEN = os.getenv("VISIONAR_API_TOKEN", "")
OPENAI_API_KEY = os.getenv("OPENAI_API_KEY", "")
OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-6.2-sol")
MAX_BODY_BYTES = 12 * 1024 * 1024
MAX_IMAGE_BYTES = 8 * 1024 * 1024
RATE_LIMIT_REQUESTS = int(os.getenv("VISIONAR_RATE_LIMIT", "30"))
RATE_LIMIT_WINDOW = 60
_rate_buckets = defaultdict(list)
_rate_lock = threading.Lock()

BASE = "/api/v1"
IMAGE_MIMES = {"image/jpeg", "image/png", "image/webp", "image/gif"}


def response_schema_analysis():
    nullable_box = {
        "anyOf": [
            {
                "type": "object",
                "properties": {
                    "x": {"type": "number"},
                    "y": {"type": "number"},
                    "width": {"type": "number"},
                    "height": {"type": "number"},
                },
                "required": ["x", "y", "width", "height"],
                "additionalProperties": False,
            },
            {"type": "null"},
        ]
    }
    component = {
        "type": "object",
        "properties": {
            "component_id": {"type": "string"},
            "component_name": {"type": "string"},
            "component_description": {"type": "string"},
            "component_function": {"type": "string"},
            "normalized_bounding_box": nullable_box,
            "segmentation_reference": {"type": ["string", "null"]},
            "confidence_score": {"type": "…4223 tokens truncated…ponent":
                output = ask_question(body, component=True)
            elif route == BASE + "/ask-question":
                output = ask_question(body)
            else:
                return self._send_json(404, {"error": {"code": "not_found", "message": "Route not found", "request_id": request_id}}, request_id)
            output["request_id"] = request_id
            self._send_json(200, output, request_id)
        except (UnicodeDecodeError, json.JSONDecodeError):
            self._send_json(400, {"error": {"code": "invalid_json", "message": "Request body must be valid JSON", "request_id": request_id}}, request_id)
        except ValueError as exc:
            self._send_json(400, {"error": {"code": "invalid_request", "message": str(exc), "request_id": request_id}}, request_id)
        except RuntimeError as exc:
            message = str(exc)
            status = 503 if "not configured" in message or "unavailable" in message else 502
            self._send_json(status, {"error": {"code": "analysis_unavailable", "message": message, "request_id": request_id}}, request_id)
        except Exception:
            self._send_json(500, {"error": {"code": "internal_error", "message": "Unexpected server error", "request_id": request_id}}, request_id)


def main():
    if HOST.lower() == "localhost":
        loopback = True
    else:
        try:
            loopback = ip_address_is_loopback(HOST)
        except ValueError:
            loopback = False
    if not loopback and not API_TOKEN:
        raise SystemExit("Refusing non-loopback bind without VISIONAR_API_TOKEN")
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print("VisionAR API listening on http://%s:%d" % (HOST, PORT))
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


def ip_address_is_loopback(host):
    import ipaddress
    return ipaddress.ip_address(host).is_loopback


if __name__ == "__main__":
    main()
