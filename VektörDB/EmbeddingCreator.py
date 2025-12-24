import requests

def get_embedding(text: str):
    res = requests.post(
        "http://localhost:11434/api/embeddings",
        json={
            "model": "nomic-embed-text",
            "prompt": text
        }
    )
    res.raise_for_status()
    return res.json()["embedding"]
