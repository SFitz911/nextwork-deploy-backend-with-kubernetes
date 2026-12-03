"""NextWork Flask backend (my re-implementation): search Hacker News stories by topic."""
import requests
from flask import Flask, jsonify
from flask_restx import Api, Resource

app = Flask(__name__)
api = Api(app, title="NextWork Flask Backend", doc="/docs")


@api.route("/contents/<string:topic>")
class SearchContents(Resource):
    def get(self, topic):
        resp = requests.get("https://hn.algolia.com/api/v1/search", params={"query": topic}, timeout=10)
        data = []
        if resp.status_code == 200:
            for hit in resp.json().get("hits", []):
                if hit.get("title") and hit.get("url"):
                    data.append({"id": hit["objectID"], "title": hit["title"], "url": hit["url"]})
        out = jsonify(outcome=data)
        out.headers.add("Access-Control-Allow-Origin", "*")
        return out


@api.route("/healthz")
class Health(Resource):
    def get(self):
        return {"status": "ok"}


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
