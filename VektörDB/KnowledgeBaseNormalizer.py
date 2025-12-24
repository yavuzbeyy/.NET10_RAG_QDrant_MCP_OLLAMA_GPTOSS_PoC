import json

with open("knowledgebase.json", "r", encoding="utf-8") as f:
    data = json.load(f)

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

documents = [
    {
        "id": item["id"],
        "text": build_text(item),
        "meta": item
    }
    for item in data
]
