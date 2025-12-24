using System.Text;
using Newtonsoft.Json;

namespace RAG_MCPServer.Services;

public class QdrantService
{
    private readonly HttpClient _http;
    private readonly IConfiguration _config;

    public QdrantService(HttpClient http, IConfiguration config)
    {
        _http = http;
        _config = config;
        
        var apiKey = _config["Qdrant:ApiKey"];
        if (!string.IsNullOrEmpty(apiKey))
        {
            _http.DefaultRequestHeaders.Add("api-key", apiKey);
        }
    }

    public async Task<List<(float score, string text)>> SearchAsync(float[] vector, int topK)
    {
        var collection = _config["Qdrant:Collection"];
        var url = $"{_config["Qdrant:Url"]}/collections/{collection}/points/search";

        var body = new
        {
            vector,
            limit = topK,
            with_payload = true
        };

        var res = await _http.PostAsync(
            url,
            new StringContent(JsonConvert.SerializeObject(body), Encoding.UTF8, "application/json")
        );

        res.EnsureSuccessStatusCode();
        var json = await res.Content.ReadAsStringAsync();
        var result = JsonConvert.DeserializeObject<dynamic>(json);

        var hits = new List<(float score, string text)>();
        foreach (var point in result!.result)
        {
            float score = point.score;
            string text = point.payload.text ?? string.Empty;
            hits.Add((score, text));
        }

        return hits;
    }
}

