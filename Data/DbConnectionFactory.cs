using MySqlConnector;
using System.Data;

namespace BaiquanProjectMgmt.Data;

/// <summary>
/// MySQL 数据库连接工厂
/// 使用 Primary Constructor (C# 12) 注入 IConfiguration
/// </summary>
public class DbConnectionFactory(IConfiguration config)
{
    private readonly string _connectionString = config.GetConnectionString("Default")
        ?? throw new ArgumentNullException("Connection string 'Default' is missing in appsettings.json");

    public IDbConnection CreateConnection() => new MySqlConnection(_connectionString);
}
