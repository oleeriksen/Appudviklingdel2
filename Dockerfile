# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Kopier csproj-filer for BlazorApp1 og Core
COPY ["BlazorApp1/BlazorApp1.csproj", "BlazorApp1/"]
COPY ["Core/Core.csproj", "Core/"]
RUN dotnet restore "BlazorApp1/BlazorApp1.csproj"

# Kopier resten af koden og kompiler til statiske filer
COPY . .
WORKDIR "/src/BlazorApp1"
RUN dotnet publish "BlazorApp1.csproj" -c Release -o /app/publish

# Runtime stage med Nginx
FROM nginx:alpine AS final
WORKDIR /usr/share/nginx/html

# Kopier de kompilerede statiske filer fra wwwroot
COPY --from=build /app/publish/wwwroot .

# Nginx konfiguration så Blazor SPA-routing virker ved refresh (F5)
RUN echo 'server { \
    listen 8080; \
    location / { \
        root /usr/share/nginx/html; \
        index index.html; \
        try_files $uri $uri/ /index.html =404; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
