# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project files first to preserve restore-layer caching.
COPY ["BlazorApp1/BlazorApp1.csproj", "BlazorApp1/"]
COPY ["Core/Core.csproj", "Core/"]
RUN dotnet restore "BlazorApp1/BlazorApp1.csproj"

# Copy the source and publish the application.
COPY . .
RUN dotnet publish "BlazorApp1/BlazorApp1.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

ENTRYPOINT ["dotnet", "BlazorApp1.dll"]
