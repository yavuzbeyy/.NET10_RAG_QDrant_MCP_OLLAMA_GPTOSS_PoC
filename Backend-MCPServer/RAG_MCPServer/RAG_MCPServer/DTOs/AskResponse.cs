namespace RAG_MCPServer.Dtos;

public class AskResponse
{
    public string Answer { get; set; } = string.Empty;
    public List<AskSource> Sources { get; set; } = new();
}
