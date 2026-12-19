import unittest
from unittest.mock import patch
import requests

from src.api_fetcher import fetch_json


class DummyResponse:
    def __init__(self, status_code=200, payload=None, should_raise=False):
        self.status_code = status_code
        self._payload = payload or {}
        self._should_raise = should_raise

    def raise_for_status(self):
        if self._should_raise:
            raise requests.HTTPError(response=self)

    def json(self):
        return self._payload


class TestFetchJson(unittest.TestCase):
    @patch("src.api_fetcher.requests.get")
    def test_success(self, mock_get):
        mock_get.return_value = DummyResponse(200, {"ok": True})
        self.assertEqual(fetch_json("https://example.test/api"), {"ok": True})

    @patch("src.api_fetcher.requests.get", side_effect=requests.Timeout("slow"))
    def test_timeout_returns_none(self, _mock_get):
        self.assertIsNone(fetch_json("https://example.test/api", timeout=1.0))

    @patch("src.api_fetcher.requests.get")
    def test_http_error_returns_none(self, mock_get):
        mock_get.return_value = DummyResponse(503, should_raise=True)
        self.assertIsNone(fetch_json("https://example.test/api"))


if __name__ == "__main__":
    unittest.main()
