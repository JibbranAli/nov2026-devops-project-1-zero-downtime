import os
import socket

from flask import Flask, jsonify, render_template

app = Flask(__name__)

# Application details shown on the home page.
# Change APP_VERSION for every new release.
APP_NAME = "DevOps Production App"
APP_VERSION = "v1.2.0"
APP_STATUS = "Running"
WELCOME_MESSAGE = "Welcome! This application is deployed safely with zero downtime."
WHATS_NEW = "New in this release: the page now shows release notes."


@app.route("/")
def home():
    # hostname tells us which container (Kubernetes pod) answered the request
    return render_template(
        "index.html",
        app_name=APP_NAME,
        version=APP_VERSION,
        status=APP_STATUS,
        message=WELCOME_MESSAGE,
        whats_new=WHATS_NEW,
        hostname=socket.gethostname(),
    )


@app.route("/health")
def health():
    # Kubernetes calls this endpoint to check if the app is healthy.
    # v1.2.0: the app is only healthy if its settings file exists.
    if not os.path.exists("settings.json"):
        app.logger.error("settings.json is missing")
        return jsonify(status="unhealthy", reason="settings.json missing"), 500
    return jsonify(status="healthy"), 200


@app.route("/version")
def version():
    return jsonify(version=APP_VERSION, hostname=socket.gethostname())


# Only used for local testing on Windows.
# In the container, Gunicorn starts the app instead.
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
