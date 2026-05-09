# WatchList+

WatchList+ e um aplicativo pessoal para acompanhar filmes, series, animes, livros e jogos. O repositorio esta organizado em dois projetos:

- `backend`: API REST em Java 21 com Spring Boot 4, Spring Security, JWT, JPA e PostgreSQL.
- `mobile`: app Flutter com tema escuro, Provider, repositórios HTTP e telas integradas ao backend.

## Funcionalidades entregues

- Cadastro e login com JWT.
- Senha armazenada com BCrypt.
- Token JWT armazenado no app com `flutter_secure_storage`.
- Rotas protegidas no backend.
- CRUD completo de itens por usuario autenticado.
- Filtros por tipo, status, favorito, nota minima, tag e busca por titulo.
- Ordenacao por titulo, cadastro, nota e atualizacao.
- Favoritar, alterar status via API e excluir com confirmacao no app.
- Dashboard com totais, agrupamentos, media de notas, favoritos, top 5 e concluidos no mes.
- Tags por usuario com relacionamento muitos-para-muitos.
- Exploracao de filmes e series pela TMDb via backend protegido por JWT.
- Adicao rapida de titulos externos a watch list, com bloqueio de duplicidade.
- Respostas de erro padronizadas.

## Requisitos

- Java 21+
- Maven 3.9+
- Docker e Docker Compose
- Flutter 3.41+ recomendado

## Rodando o banco

```bash
docker compose up -d
```

O PostgreSQL sobe em `localhost:5432` com:

- database: `watchlistplus`
- user: `watchlist`
- password: `watchlist`

## Rodando o backend

```bash
cd backend
mvn spring-boot:run
```

A API fica disponivel em:

```text
http://localhost:8080/api
```

Variaveis opcionais:

```bash
DB_URL=jdbc:postgresql://localhost:5432/watchlistplus
DB_USERNAME=watchlist
DB_PASSWORD=watchlist
JWT_SECRET=uma-chave-grande-e-segura-com-mais-de-32-caracteres
JWT_EXPIRATION_MINUTES=1440
TMDB_API_KEY=sua_chave_tmdb
```

## Rodando o app Flutter

Entre na pasta:

```bash
cd mobile
flutter pub get
flutter run
```

Por padrao o app usa `http://10.0.2.2:8080/api`, ideal para Android Emulator. Para outro alvo:

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:8080/api
```

Se voce quiser gerar as pastas nativas completas de Android/iOS/Web em uma instalacao Flutter nova:

```bash
cd mobile
flutter create .
flutter pub get
```

## Exemplos para Postman ou Insomnia

### Registrar

```http
POST http://localhost:8080/api/auth/register
Content-Type: application/json

{
  "name": "Ana Silva",
  "email": "ana@example.com",
  "password": "senha12345"
}
```

### Login

```http
POST http://localhost:8080/api/auth/login
Content-Type: application/json

{
  "email": "ana@example.com",
  "password": "senha12345"
}
```

Copie o `token` retornado e use:

```http
Authorization: Bearer SEU_TOKEN
```

### Criar item

```http
POST http://localhost:8080/api/items
Authorization: Bearer SEU_TOKEN
Content-Type: application/json

{
  "title": "Duna: Parte Dois",
  "type": "MOVIE",
  "status": "PLANNED",
  "rating": 9.0,
  "favorite": true,
  "startDate": "2026-05-09",
  "finishDate": null,
  "currentSeason": null,
  "currentEpisode": null,
  "currentPage": null,
  "totalPages": null,
  "playedHours": null,
  "completionPercentage": null,
  "notes": "Assistir no fim de semana.",
  "externalLink": "https://www.imdb.com/",
  "coverUrl": "https://example.com/capa.jpg",
  "tags": ["sci-fi", "cinema"]
}
```

### Pesquisar filmes na TMDb

```http
GET http://localhost:8080/api/explore/search?query=duna&type=movie
Authorization: Bearer SEU_TOKEN
```

### Pesquisar series na TMDb

```http
GET http://localhost:8080/api/explore/search?query=dark&type=tv
Authorization: Bearer SEU_TOKEN
```

### Pesquisar filmes e series

```http
GET http://localhost:8080/api/explore/search?query=matrix&type=all
Authorization: Bearer SEU_TOKEN
```

### Adicionar resultado externo a lista

```http
POST http://localhost:8080/api/items/from-external
Authorization: Bearer SEU_TOKEN
Content-Type: application/json

{
  "source": "TMDB",
  "externalId": "693134",
  "mediaType": "MOVIE",
  "status": "PLANNED"
}
```

### Listar com filtros

```http
GET http://localhost:8080/api/items?type=MOVIE&favorite=true&sort=rating&search=duna
Authorization: Bearer SEU_TOKEN
```

### Buscar item

```http
GET http://localhost:8080/api/items/1
Authorization: Bearer SEU_TOKEN
```

### Atualizar item

```http
PUT http://localhost:8080/api/items/1
Authorization: Bearer SEU_TOKEN
Content-Type: application/json

{
  "title": "Duna: Parte Dois",
  "type": "MOVIE",
  "status": "COMPLETED",
  "rating": 9.5,
  "favorite": true,
  "startDate": "2026-05-09",
  "finishDate": "2026-05-09",
  "notes": "Excelente.",
  "tags": ["sci-fi", "favoritos"]
}
```

### Favoritar/desfavoritar

```http
PATCH http://localhost:8080/api/items/1/favorite
Authorization: Bearer SEU_TOKEN
Content-Type: application/json

{
  "favorite": true
}
```

### Alterar status

```http
PATCH http://localhost:8080/api/items/1/status
Authorization: Bearer SEU_TOKEN
Content-Type: application/json

{
  "status": "IN_PROGRESS"
}
```

### Dashboard

```http
GET http://localhost:8080/api/dashboard/summary
Authorization: Bearer SEU_TOKEN
```

### Excluir

```http
DELETE http://localhost:8080/api/items/1
Authorization: Bearer SEU_TOKEN
```

## Estrutura

```text
backend/src/main/java/com/watchlistplus
  config
  controller
  dto
  entity
  exception
  repository
  security
  service

mobile/lib
  core
  models
  services
  repositories
  screens
  widgets
  features/auth
  features/items
  features/explore
  features/dashboard
```

## Decisoes tecnicas

- `ddl-auto=update` foi escolhido para facilitar a primeira etapa local. Em producao, troque por Flyway ou Liquibase.
- JWT e stateless session deixam o backend simples para mobile.
- Tags sao normalizadas por usuario para permitir filtros e evolucao futura.
- A chave da TMDb fica apenas no backend em `TMDB_API_KEY`; o Flutter nunca chama a TMDb diretamente.
- O app usa Provider por simplicidade e por caber bem em um projeto individual evolutivo.
