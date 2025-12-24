from qdrant_client import QdrantClient
from qdrant_client.models import VectorParams, Distance

client = QdrantClient(
    url="https://93b49384-94af-48b5-bdaf-0b0214a61494.us-east4-0.gcp.cloud.qdrant.io:6333",
    api_key="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhY2Nlc3MiOiJtIn0.xKudCUU8WUpif9QUCatOMycmUuC4-2ZrIEKluNGqn8M"
)

collection_name = "rag_knowledge_base"

client.recreate_collection(
    collection_name=collection_name,
    vectors_config=VectorParams(
        size=768,
        distance=Distance.COSINE
    )
)

print("Collection created:", collection_name)
