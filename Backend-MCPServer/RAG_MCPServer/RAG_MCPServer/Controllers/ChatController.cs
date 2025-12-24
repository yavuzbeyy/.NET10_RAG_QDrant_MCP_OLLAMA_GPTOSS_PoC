using Microsoft.AspNetCore.Mvc;
using RAG_MCPServer.Dtos;
using RAG_MCPServer.Services;

namespace RAG_MCPServer.Controllers;

[ApiController]
[Route("api/chat")]
public class ChatController : ControllerBase
{
    private readonly RagService _rag;
    private readonly OllamaService _ollama;

    public ChatController(RagService rag, OllamaService ollama)
    {
        _rag = rag;
        _ollama = ollama;
    }

    [HttpPost("ask")]
    public async Task<IActionResult> Ask([FromBody] AskRequest req)
    {
        var result = await _rag.AskAsync(req);
        return Ok(result);
    }

    [HttpPost("direct")]
    public async Task<IActionResult> DirectChat([FromBody] DirectChatRequest req)
    {
        var answer = await _ollama.ChatAsync(req.Question, req.Model);
        return Ok(new { Answer = answer });
    }
}
