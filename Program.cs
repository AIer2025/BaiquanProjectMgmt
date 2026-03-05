using BaiquanProjectMgmt.Data;
using BaiquanProjectMgmt.Services;

var builder = WebApplication.CreateBuilder(args);

// --- 1. 注册基础服务 (Dependency Injection) ---
builder.Services.AddControllers();

// 数据库连接工厂
builder.Services.AddSingleton<DbConnectionFactory>();

// 项目统计与分析引擎
builder.Services.AddScoped<AnalysisService>();

// Swagger 接口文档
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new Microsoft.OpenApi.Models.OpenApiInfo
    {
        Title = "百泉聚兴 DPMS API",
        Version = "V2.0",
        Description = "百泉聚兴(北京)科技有限公司 - 交付项目管理系统 API\n" +
                      "功能: 项目管理/阶段评审/管理员确认/成果物管理/OpenIssue/甘特图/仪表盘"
    });
});

// CORS 跨域策略
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader();
    });
});

var app = builder.Build();

// --- 2. 配置请求处理管道 ---

// 默认文件 + 静态文件
app.UseDefaultFiles();
app.UseStaticFiles();

// Swagger (仅开发环境)
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "百泉聚兴 DPMS API V2.0");
    });
}

app.UseRouting();
app.UseCors("AllowAll");
app.UseAuthorization();
app.MapControllers();

app.Run();
