using System.ComponentModel.DataAnnotations;

namespace RAG_MCPServer.Dtos;


public class AskRequest
{
    [Required]
    public string Question { get; set; } = string.Empty;
    public int MaxQuestion { get; set; }

    public int TopK { get; set; } = 5;
    public string LlmModel { get; set; } = "gpt-oss:20b";
    public string EmbeddingModel { get; set; } = "nomic-embed-text";
}

//public class AskRequest
//{
//    [Required(ErrorMessage = "Question cannot be empty")]
//    [MinLength(1, ErrorMessage = "Question must contain at least one character")]
//    public string Question { get; set; } = string.Empty;

//    [Range(1, int.MaxValue, ErrorMessage = "TopK must be greater than 0")]public int MaxQuestion { get; set; }
//    public int TopK { get; set; } = 5;

//    public string LlmModel { get; set; } = "gpt-oss:20b";
//    public string EmbeddingModel { get; set; } = "nomic-embed-text";
//}
