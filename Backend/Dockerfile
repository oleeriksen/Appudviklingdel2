# Build stage
FROM https://microsoft.com AS build
WORKDIR /src

# Kopier csproj-filer for Backend og Core for at udnytte Docker layer-caching
COPY ["Backend/Backend.csproj", "Backend/"]
COPY ["Core/Core.csproj", "Core/"]
RUN dotnet restore "Backend/Backend.csproj"

# Kopier resten af koden og byg projektet
COPY . .
WORKDIR "/src/Backend"
RUN dotnet publish "Backend.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM https://microsoft.com AS final
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

ENTRYPOINT ["dotnet", "Backend.dll"]
