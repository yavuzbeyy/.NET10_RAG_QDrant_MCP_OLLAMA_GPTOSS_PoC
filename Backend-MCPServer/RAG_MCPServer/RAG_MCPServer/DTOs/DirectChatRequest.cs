using System.ComponentModel.DataAnnotations;

namespace RAG_MCPServer.Dtos;

public class DirectChatRequest
{
    [Required(ErrorMessage = "Question cannot be empty")]
    [MinLength(1, ErrorMessage = "Question must contain at least one character")]
    public string Question { get; set; } = string.Empty;

    public string Model { get; set; } = "gpt-oss:20b";
}
