# Aprovações offline — demo Flutter

> **Código para avaliação.** Pode ser lido e executado localmente, só para avaliar o trabalho do autor. Não é permitido usar em outros projetos, distribuir ou vender. Veja [LICENSE](LICENSE).
>
> _Source available for evaluation only: you may read it and run it locally. See [LICENSE](LICENSE)._

**Demonstração no ar:** https://lucaseduardo.com/demos/mobile-flutter/ · **Portfólio:** https://lucaseduardo.com

> **Demonstração · dados fictícios.** Não tem vínculo com nenhuma empresa ou sistema. Os dados vêm de `contracts/fixtures/orders.json`.

Um app de campo para gestores aprovarem ou recusarem pedidos, inclusive sem conexão. A decisão é salva no aparelho, aparece como **"Salvo neste aparelho"** e só vira **"Confirmado pelo servidor"** depois do envio. Conflitos (outro gestor já decidiu, estoque insuficiente) ficam visíveis e são resolvidos pelo usuário.

## Roteiro de 1 minuto

1. Entre com `manager@example.com` / `demo-password` (já preenchido).
2. Desligue o interruptor **Conexão** no topo.
3. Abra um pedido, toque em **Aprovar**, confirme. Aparece "Salvo neste aparelho" e a fila mostra 1 decisão.
4. Para provocar conflito: abra a fila, toque em **Outro gestor recusa · PED-…** (simula outro gestor no servidor). Depois ligue a conexão: a decisão é enviada e aparece como **Conflito**, com as ações *Ver pedido atualizado*, *Tentar agora* e *Descartar*.
5. Recarregar a página numa rota interna (`#/orders/ord_031`) funciona, e a fila sobrevive.

## Como rodar

Requisitos: Docker. Flutter **não** é instalado no host.

```bash
./build-web.sh                 # SDK Flutter 3.50.4 em Docker: pub get, analyze, testes, build web
docker compose up -d           # serve dist-web em http://127.0.0.1:4741/demos/mobile-flutter/
docker compose down            # ao terminar
```

- `./build-web.sh` usa a imagem `portfolio-mobile-flutter:3.50.4` (construída a partir de `docker/Dockerfile.sdk`). O tarball do Flutter vem de `storage.googleapis.com` e o SHA-256 é conferido antes de extrair.
- Cache do pub: volume nomeado `portfolio-mobile-pub`. Tudo roda com `--user $(id -u):$(id -g)`.
- Adaptador de dados no build: `API_MODE=mock` (padrão, sem rede) ou `API_MODE=http API_BASE=http://127.0.0.1:4720/api ./build-web.sh`.
- Parâmetros de URL: `?palette=<id>` (ids de `assets/palettes.json`, ex.: `navy-gold`, `ice-gold`) e `?lang=pt|en|es`. Valores desconhecidos caem no padrão. O bootstrap (`web/index.html`, cópia de `packages/tokens/bootstrap.js`) resolve e guarda a escolha.

### Testes

```bash
flutter test test/unit test/widget test/contract     # dentro do build-web.sh, com --concurrency=6
cd e2e && node smoke.mjs                             # Playwright 1.65.1 (imagem mcr.microsoft.com/playwright:v1.65.1-noble)
```

- `test/unit/decision_queue_test.dart`: offline, reinício, duplicata (mesmo actionId), ordem, backoff, conflito (409), estoque insuficiente, 429, 401 com pausa, laço offline, resposta ilegível, armazenamento corrompido, troca de usuário.
- `test/unit/l10n_test.dart`: pt, en e es com as mesmas chaves e sem valor vazio. Tradução faltando quebra o teste e, portanto, o build.
- `test/contract/`: mesma suíte para o adaptador mock e o http. O http roda contra um **stub local** por padrão. Para o backend real: `ORDERS_API_URL=http://127.0.0.1:4720/api flutter test test/contract/http_contract_test.dart`.
- `test/widget/app_flow_test.dart`: fluxo offline → salvo → reconexão, motivo obrigatório na recusa, layout em 360 px.
- `e2e/smoke.mjs`: 20 verificações no build servido em `/demos/mobile-flutter/`: fluxo offline, recarga de rota, reconexão, conflito, três idiomas, paletas, iframe, ausência de requisições externas e axe.

## Arquitetura

```
lib/
  main.dart                 composição: adaptador, armazenamento, controlador
  src/domain/               modelos (Order, OrderStatus...), erros (ApiException, NetworkException), PendingDecision
  src/data/                 OrdersApi (interface), HttpOrdersApi, MockOrdersApi, SwitchableOrdersApi, storage
  src/sync/decision_queue.dart   fila persistente: ordem, backoff, idempotência, conflito, 401
  src/app/                  AppController (ChangeNotifier), roteador (go_router), paleta e tema, parâmetros de URL
  src/presentation/         telas e widgets; nenhum acesso direto a dados
  l10n/app_{pt,en,es}.arb   textos (gen-l10n); pt é o modelo
```

**Gerência de estado:** `ChangeNotifier` (`AppController` e `DecisionQueue`) com `ListenableBuilder`. Não usei Provider/Riverpod porque o estado cabe em um controlador e uma fila; uma dependência a menos.

**Roteamento:** `go_router` com hash (`#/`, `#/login`, `#/orders/:id`). A sessão é restaurada do armazenamento antes do redirecionamento, então recarregar uma rota interna mantém o usuário.

## Fila offline

- Cada toque gera um **UUID v4 (`actionId`)**, guardado junto com a decisão. Toda tentativa reenvia o **mesmo** actionId, e o servidor não aplica o efeito duas vezes.
- Persistência: `SharedPreferences` (localStorage na web). Sobrevive ao reinício. Conteúdo ilegível é guardado à parte e a fila abre vazia.
- **Uma fila por usuário:** decisões de uma pessoa nunca saem com o login de outra; voltam a aparecer quando ela entrar de novo.
- Ordem: as decisões saem na ordem de toque. Uma decisão presa (conflito ou aguardando retry) segura as seguintes do **mesmo pedido**. Pedidos diferentes seguem.
- Cada rodada tenta cada decisão no máximo uma vez. Falha de rede, resposta ilegível, 429 e 5xx voltam com **backoff** (2 s, 4 s, 8 s… até 30 s). Reconectar envia sem esperar o backoff.
- **401**: a fila pausa, nada é descartado, e o app pede login. Depois de entrar, a fila retoma.
- **409** (`invalid_transition`, `insufficient_stock`, `action_id_conflict`), **403**, **404** e **422**: viram **conflito visível**. Não há retry automático. O usuário escolhe *Ver pedido atualizado* (recarrega e descarta), *Tentar agora* (reenvia com o mesmo actionId) ou *Descartar*.
- A decisão por `code` do contrato (`Problem.code`), nunca pelo texto do servidor. Os textos da interface são locais, nos três idiomas.

**"Salvo neste aparelho" x "Confirmado pelo servidor"**: a lista e o detalhe mostram a primeira enquanto a decisão está na fila; a segunda só aparece depois de um 200 do servidor (e na lista "Confirmadas nesta sessão").

## Sessão e token

- No mobile o token fica no Keychain/Keystore (`flutter_secure_storage`).
- **Trade-off na web:** o pacote guarda o valor cifrado no `localStorage` (a chave de cifra também fica no navegador). Isso é menos seguro que o Keychain: qualquer script que rode na origem consegue ler o token. Em produção usaria cookie `HttpOnly` emitido pelo servidor. Esta demo aceita o trade-off e não o esconde.

## Mock

`MockOrdersApi` aplica as regras do contrato em memória, a partir do fixture:
- estoque: aprovar desconta; `PED-2035` (headset sem estoque) dá `insufficient_stock` e **não** consome o actionId;
- transições: só pedido pendente pode ser decidido (`invalid_transition`);
- idempotência por actionId, com `action_id_conflict` quando o mesmo id aparece em outro pedido ou decisão;
- progressão automática `approved → processing → shipped`, avançando a cada leitura (simula o processamento assíncrono);
- ordem de precedência: 401, 403, 404, 422, 409.

Tokens são sem estado (`mock.<userId>`), como um JWT, então sobrevivem a recarregar a página.

## Layout e design

- Fonte **Montserrat** (SIL Open Font License, incluída em `assets/fonts/LICENSE-Montserrat.txt`), com pt/es acentuados. Servida localmente.
- Cores só pela paleta de `palettes.json`. Nenhum widget tem cor fixa.
- Números, moeda e datas formatados pelo idioma ativo (`intl`).
- Em telas largas o app aparece com 390 px de largura, centralizado.
- Interruptor de conexão sempre visível, com estado em texto e cor.

## Build web

- `flutter build web --release --no-web-resources-cdn --base-href /demos/mobile-flutter/`: CanvasKit e fontes locais, sem CDN.
- `index.html` mostra um carregamento leve (some no evento `flutter-first-frame`). O link "← Portfólio" fica oculto dentro de iframe.
- Verificado pelo log de rede do Playwright: nenhuma requisição fora de `127.0.0.1:4741`.

## Limitações conhecidas

- **Android/iOS não testados.** Não há SDK Android na imagem e nenhum dispositivo foi usado. Não foi feito build Android.
- Contrato HTTP verificado contra o `orders-laravel` real (12/12), só na camada de dados: a interface em `API_MODE=http` não foi testada no navegador. A suíte decide pedidos da carga inicial, então exige banco recém-criado (`docker compose down -v` em `orders-laravel`).
- O mock avança o status na leitura, não no tempo.
- Não há 429 real no mock (só no adaptador http e no stub de contrato).
- `assets/fixtures/orders.json` e `assets/palettes.json` são cópias. O `build-web.sh` avisa se divergirem de `contracts/` e `packages/tokens/`.
- O `flutter analyze` reporta infos de deprecação do `package:flutter/material.dart` (Flutter 3.50 sugere `material_ui`). Não migrei, porque não verifiquei esse pacote; não são erros.
- Acessibilidade: o Flutter expõe a árvore semântica (testada no Playwright). O axe roda no shell HTML, porque o conteúdo é canvas; não é uma auditoria completa do conteúdo Flutter.
- Lista de decididos mostra as 12 mais recentes, com aviso de quantas há no total.
