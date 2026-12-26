# Contas

Aplicativo Android de controle financeiro pessoal, com API própria. Permite registrar receitas e despesas, separar o dinheiro por conta e acompanhar o resultado de cada mês.

> **Status: MVP em desenvolvimento.** O login com a Microsoft já foi testado em um celular. O cadastro de contas e lançamentos está implementado, mas ainda não foi validado de ponta a ponta no aparelho. Ainda não há ambiente de produção.

## Funcionalidades

- **Login com conta Microsoft** (Entra ID), com a sessão guardada no aparelho.
- **Lançamentos por mês**: criar, editar e excluir receitas e despesas, marcadas como efetivadas ou previstas.
- **Resumo do mês**: receitas, despesas, resultado e saldo total.
- **Contas**: criar, editar e remover, com saldo inicial e saldo atual.
- **Categorias padrão**, criadas no primeiro acesso de cada usuário.

### Regras de negócio

- O saldo das contas considera só lançamentos efetivados. As receitas e despesas do resumo mensal incluem também os previstos.
- Ao ser removida, uma conta com lançamentos é arquivada para preservar o histórico. Sem lançamentos, ela é apagada.
- Contas arquivadas não entram no saldo total.
- Cada usuário só acessa os próprios dados. A API o identifica pelo token, nunca pelo corpo da requisição.

## Tecnologias

| Parte | Tecnologias |
| --- | --- |
| App | Flutter, Riverpod, Dio, MSAL (`msal_auth`) |
| API | .NET 8, ASP.NET Core Minimal APIs, Entity Framework Core, Swagger |
| Banco | PostgreSQL |
| Autenticação | Microsoft Entra ID (OAuth 2.0 / JWT) |

## Estrutura

```text
.
├── contas-api/          API em .NET 8
│   ├── Domain/          Entidades e enums
│   ├── Application/     Serviços, DTOs e interfaces
│   ├── Infra.Data/      EF Core e repositórios
│   └── Api/             Rotas, autenticação e configuração
└── contas_app/          App Flutter para Android
    └── lib/
        ├── core/        Configuração e login
        ├── data/        Cliente da API, modelos e estado
        └── ui/          Telas
```

A API segue Clean Architecture: `Domain` não depende de nenhuma outra camada, `Application` define as interfaces e `Infra.Data` as implementa.

## Como rodar

Os comandos abaixo são para PowerShell, a partir da raiz do repositório.

### Pré-requisitos

- SDK do .NET 8 ou mais recente, com o runtime do ASP.NET Core 8
- PostgreSQL local ou Docker
- Flutter com Dart 3.14.3 ou mais recente
- Android SDK e um celular com depuração ativada, ou um emulador

### 1. Banco de dados

**Com Docker**, a configuração padrão de desenvolvimento já funciona:

```powershell
docker compose -f contas-api/docker-compose.dev.yml up -d
```

**Com um PostgreSQL instalado**, crie um banco vazio chamado `contas`, copie o modelo de configuração e ajuste usuário e senha no arquivo criado:

```powershell
Copy-Item contas-api/Api/appsettings.Development.example.json contas-api/Api/appsettings.Development.json
```

O `appsettings.Development.json` fica fora do Git. As tabelas são criadas na primeira execução da API em modo de desenvolvimento.

### 2. API

```powershell
cd contas-api/Api
$env:ASPNETCORE_ENVIRONMENT = "Development"
dotnet run --no-launch-profile --urls http://0.0.0.0:5000
```

- Verificação: <http://localhost:5000/health>
- Swagger: <http://localhost:5000/swagger>

O endereço `0.0.0.0` permite o acesso pelo celular. O perfil do Visual Studio (`launchSettings.json`) escuta só em `localhost`, nas portas 55172 (HTTPS) e 55173 (HTTP), e serve para abrir o Swagger no computador.

O Swagger ainda não tem login configurado, então as rotas `/api` respondem 401 quando chamadas por ele.

### 3. App

Com o celular na mesma rede do computador, troque `IP_DO_COMPUTADOR` pelo IP local da máquina que roda a API:

```powershell
cd contas_app
flutter pub get
flutter run --dart-define=API_URL=http://IP_DO_COMPUTADOR:5000
```

No emulador, o `--dart-define` é dispensável: o padrão `http://10.0.2.2:5000` já aponta para o computador.

Para gerar e instalar o APK de depuração:

```powershell
flutter build apk --debug --dart-define=API_URL=http://IP_DO_COMPUTADOR:5000
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Se o app não encontrar o servidor, confira se o firewall do Windows libera a porta 5000.

### Testes

```powershell
cd contas_app
flutter test
```

Por enquanto, os testes cobrem apenas a leitura de valores em formato brasileiro.

## Autenticação

O projeto usa dois registros de aplicativo no Entra ID: um para a API, que expõe o escopo `acesso`, e outro para o app Android. Os IDs no código são públicos por natureza, e o app não usa client secret.

O login no Android depende da chave que assina o APK. Em outro computador, a chave de depuração é diferente, então é preciso registrar o novo hash no Entra ID e atualizá-lo em:

- `contas_app/lib/core/config.dart` (`debugRedirectUri`)
- `contas_app/android/app/src/main/AndroidManifest.xml` (`BrowserTabActivity`)

Para usar registros próprios, troque também os IDs em `config.dart` e em `contas-api/Api/appsettings.json`.

## Rotas da API

Todas as rotas em `/api` exigem um token de acesso.

| Método | Rota | Descrição |
| --- | --- | --- |
| GET | `/health` | Verificação de saúde, sem login |
| GET | `/api/me` | Usuário autenticado |
| GET, POST | `/api/contas` | Lista e cria contas |
| PUT, DELETE | `/api/contas/{id}` | Edita e remove uma conta |
| GET, POST | `/api/categorias` | Lista e cria categorias |
| DELETE | `/api/categorias/{id}` | Remove uma categoria |
| GET | `/api/lancamentos?ano=2026&mes=12` | Lançamentos do mês, com filtro opcional `contaId` |
| POST | `/api/lancamentos` | Cria um lançamento |
| PUT, DELETE | `/api/lancamentos/{id}` | Edita e exclui um lançamento |
| GET | `/api/resumo?ano=2026&mes=12` | Resumo do mês |

## Próximos passos

- [ ] Validar o cadastro completo no celular
- [ ] Usar migrations no lugar da criação automática do banco
- [ ] Publicar a API com HTTPS
- [ ] Gerar o APK de release com chave própria
- [ ] Gerenciar categorias pelo app
- [ ] Transferências, recorrência, parcelamento, cartões e orçamentos
