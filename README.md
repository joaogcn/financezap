# FinanceZap

Controle financeiro via WhatsApp com Ruby on Rails, PostgreSQL e Evolution API.

O projeto recebe mensagens em um grupo de WhatsApp, interpreta gastos como `uber 60`, salva no banco e responde no próprio grupo com confirmação e saldo restante do budget da categoria.

## O que o app faz

- registra despesas a partir de mensagens de texto no grupo
- classifica a categoria automaticamente por palavras-chave
- mantém budgets por categoria e mês
- mostra dashboard web com gastos, categorias e limites
- responde no grupo com uma mensagem como:
  - `Gasto adicionado: uber (R$ 60,00)`
  - `Budget restante: R$ 340,00`

## Stack

- Ruby on Rails 8
- PostgreSQL
- Docker / Docker Compose
- Evolution API v2 para integração com WhatsApp

## Estrutura

- app Rails principal: raiz do repositório
- stack da Evolution API: [infra/evolution-api/docker-compose.yml](C:\Users\User\Desktop\codes\FinanceZap\infra\evolution-api\docker-compose.yml:1)

## Desenvolvimento local

### Subir a aplicação

```bash
docker compose up --build
```

Serviços:

- Rails: `http://localhost:3000`
- PostgreSQL: `localhost:5432`

### Comandos úteis

Subir migrations:

```bash
docker compose exec web bin/rails db:migrate
```

Popular base:

```bash
docker compose exec web bin/rails db:seed
```

Rodar testes:

```bash
docker compose exec web bin/rails test
```

Abrir console:

```bash
docker compose exec web bin/rails console
```

## Configuração da Evolution API

Se a Evolution ainda não estiver instalada, use os arquivos em:

- [infra/evolution-api/docker-compose.yml](C:\Users\User\Desktop\codes\FinanceZap\infra\evolution-api\docker-compose.yml:1)
- [infra/evolution-api/.env.example](C:\Users\User\Desktop\codes\FinanceZap\infra\evolution-api\.env.example:1)

Passos:

1. copiar `.env.example` para `.env`
2. subir a stack da Evolution
3. criar a instância `financezap`
4. conectar o WhatsApp via QR code
5. apontar o webhook para o FinanceZap
6. salvar o `group_identifier` real do grupo no banco

### Webhook usado pelo app

O endpoint principal é:

```text
POST /webhooks/whatsapp
```

Na prática, a configuração que estabilizou com Evolution API foi:

```json
{
  "webhook": {
    "enabled": true,
    "url": "http://host.docker.internal:3000/webhooks/whatsapp",
    "webhookByEvents": false,
    "webhookBase64": false,
    "events": ["MESSAGES_UPSERT"]
  }
}
```

### Variáveis de ambiente do app

O container `web` usa estas envs para responder de volta na Evolution API:

- `EVOLUTION_API_URL`
- `EVOLUTION_API_KEY`

Defaults locais:

```text
EVOLUTION_API_URL=http://host.docker.internal:8080
EVOLUTION_API_KEY=1234567890
```

## Modelo de dados

Entidades principais:

- `User`
- `WhatsAppGroup`
- `Category`
- `Expense`
- `Budget`

Fluxo principal:

1. webhook recebe `messages.upsert`
2. `EvolutionMessagePayload` normaliza o payload
3. `WhatsAppMessageProcessor` valida, classifica e cria `Expense`
4. `EvolutionWebhookResponder` envia a resposta textual para o grupo

## Regras atuais de negócio

- apenas mensagens de grupo são processadas
- deduplicação por `message.id` dentro do grupo
- o grupo precisa existir em `whats_app_groups.group_identifier`
- a categoria é inferida por keywords
- se não houver usuário compatível com o remetente, o app usa `User.first`
- se houver budget para a categoria no mês, a resposta inclui o saldo restante

## Limitações atuais

- a Evolution está enviando `participant` como `...@lid`, não telefone real
- por isso a identificação de usuário ainda cai no usuário padrão em muitos casos
- o parser de valor ainda interpreta o número literalmente:
  - `uber 60` => `60.0`
  - `uber 150000` => `150000.0`

## Deploy

Para um primeiro deploy com menor atrito, a recomendação é Render:

- app Rails em um Web Service
- PostgreSQL em Render Postgres
- webhook da Evolution apontando para a URL pública do app

Exemplo:

```text
https://financezap.onrender.com/webhooks/whatsapp
```

## Status

O MVP atual já:

- salva gastos vindos do WhatsApp
- cadastra categorias e budgets pela dashboard
- responde com confirmação textual no grupo

Próximos passos naturais:

- identificar usuários reais por participante do grupo
- melhorar parsing monetário
- adicionar autenticação da dashboard
- preparar deploy público
