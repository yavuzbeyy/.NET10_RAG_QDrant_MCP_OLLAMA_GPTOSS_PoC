using System.ComponentModel;
using ModelContextProtocol.Server;
using RAG_MCPServer.Dtos;
using RAG_MCPServer.Services;

namespace RAG_MCPServer.Tools;

/// <summary>
/// MCP Tools for RAG (Retrieval-Augmented Generation) operations
/// </summary>
public class RagTools
{
    private readonly RagService _ragService;
    private readonly ILogger<RagTools> _logger;

    public RagTools(RagService ragService, ILogger<RagTools> logger)
    {
        _ragService = ragService;
        _logger = logger;
    }

    /// <summary>
    /// Query the RAG knowledge base with a question and get an AI-generated answer with sources
    /// </summary>
    /// <param name="question">The question to ask the RAG system</param>
    /// <param name="topK">Number of top relevant sources to retrieve (default: 5)</param>
    /// <param name="llmModel">The LLM model to use for generating answers (default: gpt-oss:20b)</param>
    /// <param name="embeddingModel">The embedding model to use for vector search (default: nomic-embed-text)</param>
    /// <returns>Answer with relevant sources from the knowledge base</returns>
    [McpServerTool]
    [Description("Query the RAG knowledge base with a question and get an AI-generated answer with sources")]
    public async Task<AskResponse> RagQuery(
        [Description("The question to ask")] string question,
        [Description("Number of top relevant sources to retrieve")] int topK = 5,
        [Description("The LLM model to use")] string llmModel = "gpt-oss:20b",
        [Description("The embedding model to use")] string embeddingModel = "nomic-embed-text")
    {
        _logger.LogInformation("MCP Tool: rag_query called with question: {Question}", question);

        var request = new AskRequest
        {
            Question = question,
            TopK = topK,
            LlmModel = llmModel,
            EmbeddingModel = embeddingModel
        };

        var result = await _ragService.AskAsync(request);

        _logger.LogInformation("MCP Tool: rag_query returned {SourceCount} sources", result.Sources.Count);

        return result;
    }

    /// <summary>
    /// Get health status of the RAG system
    /// </summary>
    /// <returns>Health status information</returns>
    [McpServerTool]
    [Description("Check the health status of the RAG system")]
    public Task<object> RagHealth()
    {
        _logger.LogInformation("MCP Tool: rag_health called");

        return Task.FromResult<object>(new
        {
            status = "healthy",
            service = "RAG Knowledge Base",
            timestamp = DateTime.UtcNow
        });
    }
}
