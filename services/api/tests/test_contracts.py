Warning: truncated output (original token count: 1683)
Total output lines: 160

import base64
import importlib.util
import io
import json
import os
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(__file__))
sys.path.insert(0, ROOT)
spec = importlib.util.spec_from_file_location("visionar_server", os.path.join(ROOT, "server.py"))
api = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = api
spec.loader.exec_module(api)


class ContractTests(unittest.TestCase):
    def test_valid_image_data_url(self):
        raw = b"test image bytes"
        data = "data:image/jpeg;base64," + base64.b64encode(raw).decode("ascii")
        self.assertEqual(api._image_input(data, "image/jpeg"), data)

    def test_rejects_mime_mismatch(self):
        data = "data:image/png;base64," + base64.b64encode(b"bytes").decode("ascii")
        with self.assertRaises(ValueError):
            api._image_input(data, "image/jpeg")

    def test_rejects_invalid_region(self):
        with self.assertRaises(ValueError):
            api._validate_region({"x": 0.9, "y": 0.1, "width": 0.3, "height": 0.1})

    def test_valid_region_is_normalized(self):
        region = api._validate_region({"x": 0, "y": 0.2, "width": 1, "height": 0.8})
        self.assertEqual(region["height"], 0.8)

    def test_answer_schema_values_are_validated(self):
        answer = {
            "answer": "Visible evidence supports this explanation.",
            "visible_evidence": "A labeled connector is visible.",
            "inference_status": "inferred",
            "uncertainty_notes": ["The exact model is unknown."],
        }
        self.assertEqual(api._validate_answer(answer)["inference_status"], "inferred")
        answer["inference_status"] = "certain"
        with self.assertRaises(RuntimeError):
            api._validate_answer(answer)

    def test_analysis_never_trusts_model_boxes(self):
        result = {
            "scene_summary": "A visible object.",
            "main_object": {},
            "detected_components": [{"component_id": "x", "normalized_bounding_bo…683 tokens truncated…handler._send_json = lambda status, value, request_id: setattr(handler, "response", (status, value, request_id))
        return handler

    def test_health_returns_request_id(self):
        handler = self.make_handler()
        api.Handler.do_GET(handler)
        status, body, request_id = handler.response
        self.assertEqual(status, 200)
        self.assertEqual(body["status"], "ok")
        self.assertEqual(request_id, "test-request-id")

    def test_api_token_is_enforced(self):
        previous = api.API_TOKEN
        api.API_TOKEN = "test-secret"
        try:
            denied = self.make_handler(route="/api/v1/scan-history")
            api.Handler.do_GET(denied)
            self.assertEqual(denied.response[0], 401)
            allowed = self.make_handler(route="/api/v1/scan-history", headers={"Authorization": "Bearer test-secret"})
            api.Handler.do_GET(allowed)
            self.assertEqual(allowed.response[0], 200)
        finally:
            api.API_TOKEN = previous

    def test_analysis_reports_missing_server_key(self):
        previous = api.OPENAI_API_KEY
        previous_token = api.API_TOKEN
        api.OPENAI_API_KEY = ""
        api.API_TOKEN = ""
        try:
            raw = base64.b64encode(b"image-data").decode("ascii")
            body = json.dumps({"image_data": "data:image/jpeg;base64," + raw, "mime_type": "image/jpeg", "language": "en"}).encode()
            handler = self.make_handler(
                route="/api/v1/analyze-image",
                headers={"Content-Length": str(len(body)), "Content-Type": "application/json"},
                body=body,
            )
            api.Handler.do_POST(handler)
            status, payload, _ = handler.response
            self.assertEqual(status, 503)
            self.assertEqual(payload["error"]["code"], "analysis_unavailable")
        finally:
            api.OPENAI_API_KEY = previous
            api.API_TOKEN = previous_token


if __name__ == "__main__":
    unittest.main()
