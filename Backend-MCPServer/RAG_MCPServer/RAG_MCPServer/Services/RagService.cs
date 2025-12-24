using RAG_MCPServer.Dtos;

namespace RAG_MCPServer.Services;

public class RagService
{
    private readonly OllamaService _ollama;
    private readonly QdrantService _qdrant;

    public RagService(OllamaService ollama, QdrantService qdrant)
    {
        _ollama = ollama;
        _qdrant = qdrant;
    }

    public async Task<AskResponse> AskAsync(AskRequest req)
    {
        var vector = await _ollama.EmbedAsync(req.Question, req.EmbeddingModel);
        var hits = await _qdrant.SearchAsync(vector, req.TopK);

        var context = string.Join("\n", hits.Select(h => h.text));
        var answer = await _ollama.GenerateAsync(context, req.Question, req.LlmModel);

        return new AskResponse
        {
            Answer = answer,
            Sources = hits.Select(h => new AskSource
            {
                Score = h.score,
                Text = h.text
            }).ToList()
        };
    }
}