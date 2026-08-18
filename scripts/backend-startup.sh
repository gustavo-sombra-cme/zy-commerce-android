#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="/Users/gustavo.sombra/Desktop/ZippyYum/AI/Projects/ZY-Commerce/zy-commerce-backend"

export DOTNET_ROOT="/opt/homebrew/opt/dotnet@9/libexec"
export PATH="$DOTNET_ROOT:/Users/gustavo.sombra/.dotnet/tools:/opt/homebrew/bin:$PATH"

"$SCRIPT_DIR/docker-start.sh"

cd "$PROJECT_DIR"

dotnet build src/Api/Ecommerce.Api/Ecommerce.Api.csproj --no-restore --disable-build-servers -m:1

ASPNETCORE_ENVIRONMENT=Development \
ASPNETCORE_URLS='http://localhost:5015' \
ASPNETCORE_CONTENTROOT="$PROJECT_DIR/src/Api/Ecommerce.Api" \
ConnectionStrings__Auth='Server=localhost,1433;Database=EcommerceAuth;User Id=sa;Password=ZippyYum_DevPass123;TrustServerCertificate=True;Encrypt=True' \
ConnectionStrings__Catalog='Server=localhost,1433;Database=EcommerceCatalog;User Id=sa;Password=ZippyYum_DevPass123;TrustServerCertificate=True;Encrypt=True' \
ConnectionStrings__Orders='Server=localhost,1433;Database=EcommerceOrders;User Id=sa;Password=ZippyYum_DevPass123;TrustServerCertificate=True;Encrypt=True' \
Assistant__Llm__Enabled=false \
Assistant__CatalogAgent__Enabled=false \
dotnet src/Api/Ecommerce.Api/bin/Debug/net9.0/Ecommerce.Api.dll
