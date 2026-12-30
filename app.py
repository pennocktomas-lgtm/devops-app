"""Small feedback board used to demonstrate a deployment pipeline."""
import os

from flask import Flask, redirect, render_template_string, request, url_for

app = Flask(__name__)
messages = []  # held in memory, so it resets on each new deployment

PAGE = """<!doctype html>
<html lang="en-GB">
<head><meta charset="utf-8"><title>Feedback Title</title></head>
<body>
  <h1>Feedback Heading</h1>
  <p>Version: {{ version }}</p>
  <form method="post" action="{{ url_for('add') }}">
    <label for="message">Your message</label>
    <input id="message" name="message" maxlength="140" required>
    <button type="submit">Post</button>
  </form>
  <ul>{% for m in messages %}<li>{{ m }}</li>{% endfor %}</ul>
</body>
</html>"""


@app.get("/")
def index():
    return render_template_string(
        PAGE, messages=messages, version=os.getenv("APP_VERSION", "local")
    )


@app.post("/messages")
def add():
    text = request.form.get("message", "").strip()
    if text:
        messages.insert(0, text[:140])
        del messages[20:]
    return redirect(url_for("index"))


@app.get("/health")
def health():
    return {"status": "ok"}


if __name__ == "__main__":
    app.run(port=5000)
