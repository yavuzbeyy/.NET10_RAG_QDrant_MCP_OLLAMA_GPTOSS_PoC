import requests

QDRANT_URL = "https://93b49384-94af-48b5-bdaf-0b0214a61494.us-east4-0.gcp.cloud.qdrant.io:6333"
API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhY2Nlc3MiOiJtIn0.xKudCUU8WUpif9QUCatOMycmUuC4-2ZrIEKluNGqn8M"
COLLECTION_NAME = "rag_knowledge_base"

response = requests.put(
    f"{QDRANT_URL}/collections/{COLLECTION_NAME}/index",
    headers={
        "api-key": API_KEY,
        "Content-Type": "application/json"
    },
    json={
        "field_name": "kategori",
        "field_schema": "keyword"
    }
)

print("STATUS:", response.status_code)
print("BODY:", response.text)
response.raise_for_status()
