import unittest

from app import APP_NAME, APP_VERSION, app


class AppTests(unittest.TestCase):

    def setUp(self):
        # Flask test client lets us call the app without starting a server
        self.client = app.test_client()

    def test_home_page(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertIn(APP_NAME, response.get_data(as_text=True))
        self.assertIn(APP_VERSION, response.get_data(as_text=True))

    def test_health(self):
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["status"], "healthy")

    def test_version(self):
        response = self.client.get("/version")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["version"], APP_VERSION)


if __name__ == "__main__":
    unittest.main()
