#!/bin/bash
set -e

PROJECT_NAME="src"

echo "📌 Ejecutando setup..."

# Crear proyecto si no existe
if [ ! -d "$PROJECT_NAME" ]; then
    echo "📌 Creando proyecto Web API .NET 8..."
    dotnet new webapi -n $PROJECT_NAME --framework net8.0 --no-https
else
    echo "📁 Proyecto ya existe, no se crea uno nuevo."
fi

# Instalar ODBC para DB2
echo "📦 Instalando System.Data.Odbc..."
dotnet add $PROJECT_NAME package System.Data.Odbc

# Crear appsettings.json con connection string
echo "📦 Creando appsettings.json..."

cat <<EOF > $PROJECT_NAME/appsettings.json
{
  "ConnectionStrings": {
    "Db2Connection": "Driver={IBM DB2 ODBC DRIVER};Database=TESTDB;Hostname=db2_persistent;Port=50000;Protocol=TCPIP;Uid=db2inst1;Pwd=Passw0rd;CurrentSchema=TESTSCHEMA;"
  }
}
EOF

# Reemplazar Program.cs automáticamente
echo "🛠️ Configurando Program.cs con endpoints /products..."

cat <<'EOF' > $PROJECT_NAME/Program.cs
using System.Data.Odbc;

var builder = WebApplication.CreateBuilder(args);

// Swagger
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Obtener connectionString desde appsettings.json
string connectionString = builder.Configuration.GetConnectionString("Db2Connection");

// Endpoint de prueba original
var summaries = new[]
{
    "Freezing", "Bracing", "Chilly", "Cool", "Mild", "Warm", "Balmy", "Hot", "Sweltering", "Scorching"
};

app.MapGet("/weatherforecast", () =>
{
    var forecast = Enumerable.Range(1, 5).Select(index =>
        new WeatherForecast(
            DateOnly.FromDateTime(DateTime.Now.AddDays(index)),
            Random.Shared.Next(-20, 55),
            summaries[Random.Shared.Next(summaries.Length)]
        ))
        .ToArray();
    return forecast;
})
.WithName("GetWeatherForecast")
.WithOpenApi();

// 🚀 GET /products - Obtener todos los productos
app.MapGet("/products", () =>
{
    var products = new List<Dictionary<string, object>>();

    try
    {
        using (var connection = new OdbcConnection(connectionString))
        {
            connection.Open();

            string query = "SELECT * FROM PRODUCTS";

            using (var command = new OdbcCommand(query, connection))
            using (var reader = command.ExecuteReader())
            {
                while (reader.Read())
                {
                    var product = new Dictionary<string, object>();

                    for (int i = 0; i < reader.FieldCount; i++)
                    {
                        product[reader.GetName(i)] = reader.GetValue(i);
                    }

                    products.Add(product);
                }
            }
        }

        return Results.Ok(products);
    }
    catch (Exception ex)
    {
        return Results.Problem($"Error al obtener productos: {ex.Message}");
    }
})
.WithName("GetProducts")
.WithOpenApi();

// 🚀 POST /products - Insertar un nuevo producto
app.MapPost("/products", (ProductCreateDto product) =>
{
    try
    {
        using (var connection = new OdbcConnection(connectionString))
        {
            connection.Open();

            string query = @"
                INSERT INTO PRODUCTS (ID, NAME, DESCRIPTION, PRICE, STOCK, CREATED_DATE) 
                VALUES (?, ?, ?, ?, ?, CURRENT DATE)";

            using (var command = new OdbcCommand(query, connection))
            {
                command.Parameters.AddWithValue("@ID", product.Id);
                command.Parameters.AddWithValue("@NAME", product.Name);
                command.Parameters.AddWithValue("@DESCRIPTION", product.Description ?? (object)DBNull.Value);
                command.Parameters.AddWithValue("@PRICE", product.Price);
                command.Parameters.AddWithValue("@STOCK", product.Stock);

                int rowsAffected = command.ExecuteNonQuery();

                if (rowsAffected > 0)
                {
                    return Results.Created($"/products/{product.Id}", new { 
                        message = "Producto creado exitosamente",
                        id = product.Id 
                    });
                }
                else
                {
                    return Results.Problem("No se pudo insertar el producto");
                }
            }
        }
    }
    catch (Exception ex)
    {
        return Results.Problem($"Error al crear producto: {ex.Message}");
    }
})
.WithName("CreateProduct")
.WithOpenApi();

// 🚀 GET /products/{id} - Obtener un producto por ID
app.MapGet("/products/{id}", (int id) =>
{
    try
    {
        using (var connection = new OdbcConnection(connectionString))
        {
            connection.Open();

            string query = "SELECT * FROM PRODUCTS WHERE ID = ?";

            using (var command = new OdbcCommand(query, connection))
            {
                command.Parameters.AddWithValue("@ID", id);

                using (var reader = command.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        var product = new Dictionary<string, object>();

                        for (int i = 0; i < reader.FieldCount; i++)
                        {
                            product[reader.GetName(i)] = reader.GetValue(i);
                        }

                        return Results.Ok(product);
                    }
                    else
                    {
                        return Results.NotFound(new { message = $"Producto con ID {id} no encontrado" });
                    }
                }
            }
        }
    }
    catch (Exception ex)
    {
        return Results.Problem($"Error al obtener producto: {ex.Message}");
    }
})
.WithName("GetProductById")
.WithOpenApi();

app.Run();

record WeatherForecast(DateOnly Date, int TemperatureC, string? Summary)
{
    public int TemperatureF => 32 + (int)(TemperatureC / 0.5556);
}

record ProductCreateDto(int Id, string Name, string? Description, decimal Price, int Stock);
EOF

echo "✅ Setup completo."