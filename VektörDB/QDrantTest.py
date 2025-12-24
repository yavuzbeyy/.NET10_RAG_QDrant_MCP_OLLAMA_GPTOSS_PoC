import requests

# --- Yapılandırma ---
QDRANT_URL = "https://93b49384-94af-48b5-bdaf-0b0214a61494.us-east4-0.gcp.cloud.qdrant.io:6333"
API_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhY2Nlc3MiOiJtIn0.xKudCUU8WUpif9QUCatOMycmUuC4-2ZrIEKluNGqn8M"
COLLECTION_NAME = "rag_knowledge_base"

# --- Ollama Embedding Fonksiyonu ---
def get_embedding(text: str):
    try:
        res = requests.post(
            "http://localhost:11434/api/embeddings",
            json={"model": "nomic-embed-text", "prompt": text},
            timeout=30
        )
        res.raise_for_status()
        return res.json()["embedding"]
    except Exception as e:
        print(f"Ollama Bağlantı Hatası: {e}")
        return None

# --- Arama İşlemi ---
#query = "Yavuz Selim Şahin nerede doğdu?"
query = "Yavuz Selim Şahin eğitim bilgileri hakkında bilgilendirir misin?"

query_vector = get_embedding(query)

print("\n---- EMBED VEKTÖRLER----")
print(query_vector)

if query_vector:
    # Qdrant Filtreleme ve Arama Payload'ı
    payload = {
        "vector": query_vector,
        "limit": 3,
        "with_payload": True
    }

    try:
        search_url = f"{QDRANT_URL}/collections/{COLLECTION_NAME}/points/search"
        response = requests.post(
            search_url,
            headers={
                "api-key": API_KEY,
                "Content-Type": "application/json"
            },
            json=payload,
            timeout=30
        )

        # Hata kontrolü
        if response.status_code != 200:
            print(f"Qdrant Hatası ({response.status_code}): {response.text}")
        else:
            results = response.json().get("result", [])

            print("\n---- ARAMA SONUÇLARI ----")
            if not results:
                print("Eşleşen sonuç bulunamadı. (Filtre değerlerini veya veritabanını kontrol edin)")
            
            for r in results:
                score = r.get("score", 0)
                payload_data = r.get("payload", {})
                text = payload_data.get("text", "Metin alanı bulunamadı")
                
                print(f"Skor: {score:.4f}")
                print(f"İçerik: {text}")
                print("-" * 40)

    except Exception as e:
        print(f"İstek Hatası: {e}")
else:
    print("Vektör oluşturulamadığı için arama yapılamadı.")