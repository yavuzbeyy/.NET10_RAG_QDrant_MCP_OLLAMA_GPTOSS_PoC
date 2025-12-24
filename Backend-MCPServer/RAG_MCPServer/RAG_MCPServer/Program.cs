using RAG_MCPServer.Services;
using RAG_MCPServer.Tools;
using ModelContextProtocol.Server;
using Microsoft.Extensions.Logging;

var builder = WebApplication.CreateBuilder(args);

// Configure logging to stderr for MCP compatibility
builder.Logging.ClearProviders();
builder.Logging.AddConsole(consoleLogOptions =>
{
    // Configure all logs to go to stderr (required for MCP)
    consoleLogOptions.LogToStandardErrorThreshold = LogLevel.Trace;
});

// Add services to the container.

builder.Services.AddControllers();
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
builder.Services.AddOpenApi();



// Add HttpClient for external services
builder.Services.AddHttpClient<OllamaService>();
builder.Services.AddHttpClient<QdrantService>();

// Register RAG services
builder.Services.AddScoped<OllamaService>();
builder.Services.AddScoped<QdrantService>();
builder.Services.AddScoped<RagService>();

builder.Services.AddHttpClient<OllamaService>(client =>
{
    client.Timeout = Timeout.InfiniteTimeSpan;
});

// Register MCP Tools
builder.Services.AddScoped<RagTools>();

// Add MCP Server with Stdio transport
builder.Services
    .AddMcpServer()
    .WithStdioServerTransport()
    .WithToolsFromAssembly();

// Add CORS for frontend
builder.Services.AddCors(options =>
{
    options.AddDefaultPolicy(policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

var app = builder.Build();

// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseCors();

app.UseHttpsRedirection();

app.UseAuthorization();

app.MapControllers();

app.Run();
