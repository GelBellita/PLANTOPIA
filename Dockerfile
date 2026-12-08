# Builds and runs Plantopia for hosting (used by Render).
# The hosted demo uses SQLite, so it needs no SQL Server.

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY Plantopia/Plantopia.csproj Plantopia/
RUN dotnet restore Plantopia/Plantopia.csproj
COPY Plantopia/ Plantopia/
RUN dotnet publish Plantopia/Plantopia.csproj -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app/publish .
RUN mkdir -p /app/data
ENV ASPNETCORE_HTTP_PORTS=10000 \
    ASPNETCORE_ENVIRONMENT=Production \
    DatabaseProvider=Sqlite \
    ConnectionStrings__Sqlite="Data Source=/app/data/plantopia.db"
EXPOSE 10000
ENTRYPOINT ["dotnet", "Plantopia.dll"]
