# Evolution API

Stack local da Evolution API v2 para desenvolvimento do FinanceZap.

## Preparar

Copie `.env.example` para `.env` e ajuste pelo menos:

- `EVO_APIKEY`
- `EVO_SERVER_URL`

Para uso local, o default esperado e:

```text
EVO_SERVER_URL=http://localhost:8080
```

## Subir

```powershell
cd infra/evolution-api
docker compose up -d
```

## Validar

```powershell
docker compose logs -f evolution-api
```

A API deve ficar acessivel em:

```text
http://localhost:8080
```

## Servicos expostos

- Evolution API: `localhost:8080`
- PostgreSQL da Evolution: `localhost:5433`
- Redis da Evolution: `localhost:6380`

## Proximo passo

Depois da stack subir, use a `EVO_URL`:

```text
http://localhost:8080
```

E siga a configuracao da instance no `README.md` da raiz do projeto.
