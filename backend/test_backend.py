import unittest
import json
import os
import sys
import asyncio
from unittest.mock import patch, MagicMock
from fastapi.testclient import TestClient

from main import app
import scraper
from scraper import (
    haversine_distance,
    categorize_stay,
    run_scraper,
    scrape_nearby_stays,
    scrape_with_osm_api,
    OUTPUT_FILE
)

class TestOKKOBackend(unittest.TestCase):

    def setUp(self):
        self.client = TestClient(app)

    def test_01_read_root(self):
        """Test GET / root endpoint."""
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        data = response.json()
        self.assertEqual(data["status"], "online")
        self.assertIn("endpoints", data)

    def test_02_haversine_distance_valid(self):
        """Test Haversine distance formula with valid coordinates."""
        dist = haversine_distance(11.9404, 108.4377, 11.8984, 108.4358)
        self.assertTrue(4.0 <= dist <= 5.0, f"Distance expected ~4.6km, got {dist}")

    def test_03_haversine_invalid_coordinates(self):
        """Test Haversine distance with extreme/invalid coordinates (causes ValueError in asin)."""
        print("\n[TEST] Testing Haversine with extreme lat/lon...")
        try:
            dist = haversine_distance(90.0, 0.0, -90.0, 180.0)
            print(f"Dist returned: {dist}")
        except ValueError as e:
            print(f"BUG CONFIRMED: haversine_distance raised ValueError: {e}")

    def test_04_categorize_stay(self):
        """Test stay categorization logic."""
        self.assertEqual(categorize_stay("Memory Homestay")["type"], "Homestay")
        self.assertEqual(categorize_stay("Hoa Hong Motel")["type"], "Motel")
        self.assertEqual(categorize_stay("Palace Hotel")["type"], "Hotel")

    def test_05_get_stays_endpoint(self):
        """Test GET /api/stays."""
        response = self.client.get("/api/stays")
        self.assertEqual(response.status_code, 200)
        data = response.json()
        self.assertIsInstance(data, list)

    def test_06_crawl_nearby_valid(self):
        """Test GET /api/crawl_nearby with valid query params."""
        response = self.client.get("/api/crawl_nearby?lat=11.9404&lon=108.4377&radius_km=3.0")
        self.assertEqual(response.status_code, 200)
        data = response.json()
        self.assertIsInstance(data, list)

    def test_07_crawl_nearby_invalid_coords(self):
        """Test GET /api/crawl_nearby with out-of-range lat/lon."""
        print("\n[TEST] Testing GET /api/crawl_nearby with invalid coordinates...")
        response = self.client.get("/api/crawl_nearby?lat=999.0&lon=888.0&radius_km=5.0")
        print(f"Response status: {response.status_code}, Body: {response.json()}")

    def test_08_playwright_asyncio_event_loop_bug(self):
        """Test calling run_scraper inside a running asyncio event loop."""
        print("\n[TEST] Testing run_scraper inside active event loop...")
        async def run_in_loop():
            # simulate running run_scraper in async context (like FastAPI endpoint)
            try:
                run_scraper("homestay Đà Lạt", 5)
                print("run_scraper completed without error in loop")
            except RuntimeError as e:
                print(f"BUG CONFIRMED: asyncio.run failed inside active loop: {e}")
            except Exception as e:
                print(f"Other exception: {type(e)} - {e}")
        
        asyncio.run(run_in_loop())

    def test_09_playwright_href_index_error(self):
        """Test coords extraction bug in Playwright scraper when href has @ but no comma."""
        href = "https://www.google.com/maps/place/test/@11.9385"
        if "@" in href:
            coords_part = href.split("@")[1].split(",")[0:2]
            try:
                lat = float(coords_part[0])
                lon = float(coords_part[1])
            except IndexError as e:
                print(f"\nBUG CONFIRMED: href splitting raised IndexError: {e}")

    def test_10_osm_scraper_display_name_empty(self):
        """Test OSM scraper handling items with missing or empty display_name/lat/lon."""
        fake_data = [
            {"display_name": "", "lat": "11.9404", "lon": "108.4377"},
            {"display_name": "Test Place, Da Lat", "lat": None, "lon": "108.4377"},
        ]
        with patch("requests.get") as mock_get:
            mock_resp = MagicMock()
            mock_resp.status_code = 200
            mock_resp.json.return_value = fake_data
            mock_get.return_value = mock_resp
            
            try:
                res = scrape_with_osm_api("test", 5)
                print(f"OSM scraper result count: {len(res)}")
            except Exception as e:
                print(f"\nBUG CONFIRMED: OSM scraper crashed on malformed item: {type(e)} - {e}")

if __name__ == "__main__":
    unittest.main()
