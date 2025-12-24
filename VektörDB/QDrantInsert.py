import json
import requests
from qdrant_client import QdrantClient
from qdrant_client.models import PointStruct

# -----------------------------
# Qdrant Client
# -----------------------------
client = QdrantClient(
    url="https://93b49384-94af-48b5-bdaf-0b0214a61494.us-east4-0.gcp.cloud.qdrant.io:6333",
    api_key="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhY2Nlc3MiOiJtIn0.xKudCUU8WUpif9QUCatOMycmUuC4-2ZrIEKluNGqn8M"
)

COLLECTION_NAME = "rag_knowledge_base"

# -----------------------------
# Ollama Embedding
# -----------------------------
def get_embedding(text: str):
    response = requests.post(
        "http://localhost:11434/api/embeddings",
        json={
            "model": "nomic-embed-text",
            "prompt": text
        }
    )
    response.raise_for_status()
    return response.json()["embedding"]

# -----------------------------
# JSON -> RAG Text Builder
# -----------------------------
def build_text(item):
    parts = []
    parts.append(f"Kategori: {item.get('kategori')}")
    if item.get("alt_kategori"):
        parts.append(f"Alt Kategori: {item.get('alt_kategori')}")
    if item.get("kurum"):
        parts.append(f"Kurum: {item.get('kurum')}")
    if item.get("detay"):
        parts.append(f"Detay: {item.get('detay')}")
    parts.append(f"İçerik: {item.get('icerik')}")
    return "\n".join(parts)

# -----------------------------
# Load Knowledge Base
# -----------------------------
with open("knowledgebase.json", "r", encoding="utf-8") as f:
    data = json.load(f)

documents = []
for item in data:
    documents.append({
        "id": item["id"],
        "text": build_text(item),
        "meta": item
    })

print(f"{len(documents)} adet doküman yüklendi.")

# -----------------------------
# Insert into Qdrant
# -----------------------------
points = []

for doc in documents:
    embedding = get_embedding(doc["text"])
    points.append(
        PointStruct(
            id=doc["id"],
            vector=embedding,
            payload={
                "text": doc["text"],
                "kategori": doc["meta"].get("kategori"),
                "alt_kategori": doc["meta"].get("alt_kategori"),
                "kurum": doc["meta"].get("kurum")
            }
        )
    )

client.upsert(
    collection_name=COLLECTION_NAME,
    points=points
)

print("✅ Knowledge base başarıyla Qdrant'a yazıldı.")
