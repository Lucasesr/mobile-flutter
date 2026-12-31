#!/usr/bin/env bash
# Gera dist-web/ (build estático, base /demos/mobile-flutter/) usando o SDK Flutter em Docker.
# Uso: ./build-web.sh            (API mock, padrão público)
#      API_MODE=http API_BASE=http://127.0.0.1:4720/api ./build-web.sh
set -euo pipefail
cd "$(dirname "$0")"

IMAGE=portfolio-mobile-flutter:3.50.4
API_MODE="${API_MODE:-mock}"
API_BASE="${API_BASE:-http://localhost:4720/api}"
PUB_VOLUME=portfolio-mobile-pub

docker build -q -t "$IMAGE" -f docker/Dockerfile.sdk docker >/dev/null

flutter_in_docker() {
  docker run --rm --user "$(id -u):$(id -g)" \
    -e HOME=/work/home \
    -v "$PWD":/app \
    -v "$PUB_VOLUME":/work/pub-cache \
    -w /app "$IMAGE" "$@"
}

# Pub, análise e testes rodam em sequência: compartilham .dart_tool e o lock do pub.
# O fixture e a paleta são cópias de contracts/ e packages/tokens/: avisa se divergirem (repo completo).
if [ -f ./contracts/fixtures/orders.json ]; then
  cmp -s ./contracts/fixtures/orders.json assets/fixtures/orders.json || echo "aviso: assets/fixtures/orders.json difere de contracts/fixtures/orders.json" >&2
fi
if [ -f ./packages/tokens/palettes.json ]; then
  cmp -s ./packages/tokens/palettes.json assets/palettes.json || echo "aviso: assets/palettes.json difere de packages/tokens/palettes.json" >&2
fi

flutter_in_docker flutter pub get
flutter_in_docker flutter analyze --no-fatal-infos
flutter_in_docker flutter test --concurrency=6 test/unit test/widget test/contract

# O build só sai se as traduções estiverem completas (test/unit/l10n_test.dart já falhou antes se não estiverem).
flutter_in_docker flutter build web --release \
  --no-web-resources-cdn \
  --base-href /demos/mobile-flutter/ \
  --dart-define=API_MODE="$API_MODE" \
  --dart-define=API_BASE="$API_BASE" \
  -o build/web

# Esvazia e recarrega a mesma pasta: o bind mount do compose continua válido após rebuild.
mkdir -p dist-web
find dist-web -mindepth 1 -delete
cp -a build/web/. dist-web/
rm -rf build

# O loader do Flutter contém URLs de CDN só como fallback de código (inativo com --no-web-resources-cdn).
# A prova de que nada é requisitado de fora é o log de rede do Playwright (e2e/smoke.mjs), não este grep.
if grep -rIl -E "gstatic\.com|googleapis\.com|fonts\.google" dist-web >/dev/null; then
  echo "aviso: strings de CDN aparecem no código do loader (fallback inativo); conferir com e2e/smoke.mjs" >&2
fi
# Cada arquivo abaixo de 25 MiB.
if find dist-web -type f -size +25M | grep -q .; then
  echo "ERRO: arquivo acima de 25 MiB em dist-web" >&2
  exit 1
fi
echo "dist-web pronto: $(du -sh dist-web | cut -f1), $(find dist-web -type f | wc -l) arquivos"
