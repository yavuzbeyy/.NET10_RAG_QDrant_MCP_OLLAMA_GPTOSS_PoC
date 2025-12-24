using Newtonsoft.Json;
using System.Text;

namespace RAG_MCPServer.Services;

public class OllamaService
{
    private readonly HttpClient _http;
    private readonly IConfiguration _config;

    public OllamaService(HttpClient http, IConfiguration config)
    {
        _http = http;
        _config = config;
    }

    public async Task<float[]> EmbedAsync(string text, string model)
    {
        var body = new { model, prompt = text };

        var res = await _http.PostAsync(
            $"{_config["Ollama:BaseUrl"]}/api/embeddings",
            new StringContent(JsonConvert.SerializeObject(body), Encoding.UTF8, "application/json")
        );

        res.EnsureSuccessStatusCode();
        var json = await res.Content.ReadAsStringAsync();
        return JsonConvert.DeserializeObject<dynamic>(json)!.embedding.ToObject<float[]>();
    }

    public async Task<string> GenerateAsync(string context, string question, string model)
    {
        var body = new
        {
            model,
            messages = new[]
            {
                new { role = "system", content = "Answer only using given context. If missing say 'Bilgi bulunamadý'." },
                new { role = "user", content = $"Context:\n{context}\n\nQuestion:\n{question}" }
            },
            temperature = 0.2,
            stream = false  // Bu satýrý ekleyin
        };

        var res = await _http.PostAsync(
            $"{_config["Ollama:BaseUrl"]}/api/chat",
            new StringContent(JsonConvert.SerializeObject(body), Encoding.UTF8, "application/json")
        );

                res.EnsureSuccessStatusCode();
                var json = await res.Content.ReadAsStringAsync();
                return JsonConvert.DeserializeObject<dynamic>(json)!.message.content;
            }

            public async Task<string> ChatAsync(string question, string model)
            {
                var body = new
                {
                    model,
                    messages = new[]
                    {
                        new { role = "user", content = question }
                    },
                    temperature = 0.7,
                    stream = false
                };

                var res = await _http.PostAsync(
                    $"{_config["Ollama:BaseUrl"]}/api/chat",
                    new StringContent(JsonConvert.SerializeObject(body), Encoding.UTF8, "application/json")
                );

                res.EnsureSuccessStatusCode();
                var json = await res.Content.ReadAsStringAsync();
                return JsonConvert.DeserializeObject<dynamic>(json)!.message.content;
            }
        }
