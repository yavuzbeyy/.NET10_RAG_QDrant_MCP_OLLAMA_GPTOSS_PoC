using Microsoft.AspNetCore.Mvc;
using RAG_MCPServer.Dtos;
using RAG_MCPServer.Services;

namespace RAG_MCPServer.Controllers;

[ApiController]
[Route("mcp")]
public class McpController : ControllerBase
{
    private readonly RagService _rag;
    private readonly ILogger<McpController> _logger;

    public McpController(RagService rag, ILogger<McpController> logger)
    {
        _rag = rag;
        _logger = logger;
    }

    [HttpPost("query")]
    public async Task<IActionResult> Query([FromBody] AskRequest req)
    {
        try
        {
            _logger.LogInformation("MCP Server received query: {Question}", req.Question);
            
            var result = await _rag.AskAsync(req);
            
            _logger.LogInformation("MCP Server response generated with {SourceCount} sources", result.Sources.Count);
            
            return Ok(new
            {
                success = true,
                data = result,
                timestamp = DateTime.UtcNow
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing MCP query");
            return StatusCode(500, new
            {
                success = false,
                error = ex.Message,
                timestamp = DateTime.UtcNow
            });
        }
    }

    [HttpGet("health")]
    public IActionResult Health()
    {
        return Ok(new
        {
            status = "healthy",
            service = "RAG MCP Server",
            timestamp = DateTime.UtcNow
        });
    }
}
