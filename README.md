# Email Parser System

Sistema de processamento automatizado de emails (.eml) para extração de informações de clientes.

## Sobre o Projeto

Desenvolvi este sistema em Ruby on Rails para processar arquivos `.eml` de diferentes remetentes, extrair informações estruturadas de clientes (nome, email, telefone, produto de interesse) e persistir em banco de dados com histórico completo de processamento.

### Tecnologias

- Ruby 3.3.8
- Rails 7.2.2
- PostgreSQL 16
- Redis 7
- Sidekiq 8.0.7
- RSpec 3.13
- Bootstrap 5.3
- Docker & Docker Compose

### Arquitetura

Utilizei o **Strategy Pattern** para permitir que novos parsers sejam adicionados sem modificar código existente (Open/Closed Principle).

**4 Classes Principais:**

1. **EmailProcessor** - Orquestra o processamento
2. **BaseParser** - Classe abstrata que define o contrato para todos os parsers
3. **SupplierAParser** - Processa emails do FornecedorA
4. **PartnerBParser** - Processa emails do ParceiroB

**Auto-Discovery de Parsers:**

Implementei um sistema de auto-discovery que detecta automaticamente todos os parsers disponíveis. Para adicionar um novo parser, basta:

1. Criar arquivo em `app/services/parsers/novo_parser.rb`
2. Herdar de `BaseParser`
3. Implementar `can_handle?` e métodos de extração
4. Pronto! O sistema detecta automaticamente

### Funcionalidades Extras

Além dos requisitos do desafio, implementei melhorias para tornar o sistema mais robusto:

- **UUID como Primary Key** - Segurança (IDs não sequenciais) e escalabilidade
- **Upload Múltiplo** - Permite enviar vários arquivos de uma vez
- **Auto-discovery de Parsers** - Adicionar parser sem modificar EmailProcessor
- **Paginação** - Performance em listas com muitos registros
- **3º Parser (SupplierC)** - Demonstra extensibilidade do sistema

---

## Como Rodar o Projeto

### Pré-requisitos

- [Docker](https://docs.docker.com/get-docker/)
- [Docker Compose](https://docs.docker.com/compose/install/)

### 1. Clone o Repositório

```bash
git clone https://github.com/JeffDev17/email-parser.git
cd email-parser
```

### 2. Configure as Variáveis de Ambiente

```bash
cp docker.env.example docker.env
```

A configuração padrão já funciona. Edite apenas se necessário.

### 3. Suba o Ambiente

Este comando irá construir e iniciar PostgreSQL, Redis, Rails e Sidekiq:

```bash
docker-compose up --build -d
```

Aguarde 1-2 minutos para que todos os serviços inicializem.

### 4. Configure o Banco de Dados

```bash
docker-compose exec web rails db:create db:migrate
```

### 5. Acesse a Aplicação

Abra o navegador: **http://localhost:3000**

### Parar o Ambiente

```bash
docker-compose down
```

---

## Como Usar

### 1. Enviar Email para Processamento

**Via Interface Web (Recomendado):**

1. Acesse http://localhost:3000
2. Clique em **"Select .eml file(s)"**
3. Selecione um ou múltiplos arquivos `.eml`
4. Clique em **"Upload and Process"**
5. O sistema processa em background e redireciona automaticamente

**Via Console Rails:**

```bash
docker-compose exec web rails console
EmailProcessor.process('emails/email1.eml')
```

### 2. Visualizar Clientes Cadastrados

Acesse: **http://localhost:3000/customers**

Lista todos os clientes extraídos com sucesso, mostrando:
- Nome
- Email
- Telefone
- Código do Produto
- Data de Cadastro

### 3. Visualizar Logs de Processamento

Acesse: **http://localhost:3000/processing_logs**

Mostra histórico completo de processamentos (sucessos e falhas) com:
- Nome do arquivo
- Remetente
- Status (Success/Failure)
- Dados extraídos ou mensagem de erro
- Data/Hora

**Filtros disponíveis:**
- All (todos)
- Success (apenas sucessos)
- Failures (apenas falhas)

---

## Testes

O sistema possui **118 testes** cobrindo:
- Parsers (todos os cenários: sucesso, falhas, edge cases)
- EmailProcessor (seleção de parser, criação de customer, logs)
- Background Jobs
- Models (validações, normalizações)
- Requests (upload, listagens, erros)

### Executar Testes

```bash
# Todos os testes
docker-compose exec web rspec

# Apenas parsers
docker-compose exec web rspec spec/services/parsers/

# Apenas um arquivo
docker-compose exec web rspec spec/services/email_processor_spec.rb
```

**Todos os testes devem passar:**
```
118 examples, 0 failures
```

---

## Estrutura do Projeto

```
app/
├── controllers/
│   ├── customers_controller.rb      # Lista de clientes
│   ├── emails_controller.rb         # Upload de arquivos .eml
│   └── processing_logs_controller.rb # Logs de processamento
├── models/
│   ├── customer.rb                  # Cliente
│   └── processing_log.rb            # Log de processamento
├── services/
│   └── email_processor.rb           # Orquestrador principal
├── services/parsers/
│   ├── base_parser.rb               # Parser abstrato
│   ├── supplier_a_parser.rb         # Parser FornecedorA
│   ├── partner_b_parser.rb          # Parser ParceiroB
│   └── supplier_c_parser.rb         # Parser FornecedorC
└── jobs/
    ├── process_email_job.rb         # Job de processamento
    └── cleanup_old_logs_job.rb      # Limpeza automática

spec/                                # 118 testes RSpec
emails/                              # Arquivos .eml de exemplo
```

---

## Regras de Negócio

### Validação de Contato

Um cliente é considerado válido se tiver **pelo menos** email OU telefone:

```ruby
# Válido
{ name: "João", email: "joao@email.com", phone: nil }

# Válido
{ name: "Maria", email: nil, phone: "11999999999" }

# Inválido - processamento falha
{ name: "Pedro", email: nil, phone: nil }
```

### Normalização de Telefone

Implementei normalização automática para formato internacional:

```
(11) 91234-5678  →  5511912345678
11912345678      →  5511912345678
```

### Limpeza Automática de Logs

Configurei um job Sidekiq Cron que roda **diariamente às 2h** e remove logs com mais de **90 dias**.

**Executar manualmente:**

```bash
docker-compose exec web rails runner "CleanupOldLogsJob.perform_now"
```

---

## Banco de Dados

### Customers

| Campo | Tipo | Descrição |
|-------|------|-----------|
| id | UUID | Primary key |
| name | string | Nome do cliente |
| email | string | Email (nullable) |
| phone | string | Telefone normalizado |
| product_code | string | Código do produto |
| subject | string | Assunto do email |

### ProcessingLogs

| Campo | Tipo | Descrição |
|-------|------|-----------|
| id | UUID | Primary key |
| filename | string | Arquivo processado |
| sender | string | Email do remetente |
| status | enum | success ou failure |
| extracted_data | jsonb | Dados extraídos |
| error_message | text | Mensagem de erro |

**Escolhi UUIDs** para evitar exposição de quantidade de registros e facilitar distribuição futura.

---

## Decisões Técnicas

### Strategy Pattern

Cada parser é uma estratégia independente. O EmailProcessor pergunta para cada parser "você processa este email?" através do método `can_handle?`. O primeiro que responder `true` é escolhido.

Isso permite adicionar novos parsers sem modificar código existente (Open/Closed Principle).

### Auto-Discovery

Ao invés de registrar parsers manualmente em um array, usei `Parsers::BaseParser.descendants` para detectar automaticamente todas as classes que herdam de `BaseParser`.

Isso melhora a Developer Experience: criar arquivo → funciona automaticamente.

### Background Jobs

O processamento pode demorar. Com Sidekiq, o usuário recebe resposta imediata e o job processa em paralelo. Isso melhora a UX e permite escalabilidade horizontal.

### Upload Múltiplo

Implementei suporte a múltiplos arquivos para melhorar a experiência do usuário em cenários reais de importação em lote.

---

## Comandos Úteis

### Logs

```bash
# Logs do Rails
docker-compose logs -f web

# Logs do Sidekiq
docker-compose logs -f sidekiq

# Todos os logs
docker-compose logs -f
```

### Console Rails

```bash
docker-compose exec web rails console

# Verificar últimos logs
ProcessingLog.order(created_at: :desc).limit(5)

# Verificar clientes de hoje
Customer.where('created_at >= ?', Date.today)
```

### Reset Completo

```bash
docker-compose down -v
docker-compose up --build -d
docker-compose exec web rails db:create db:migrate
```

---

## Checklist de Requisitos

- [x] 4 classes principais (EmailProcessor, BaseParser, 2+ parsers)
- [x] Strategy Pattern implementado
- [x] Fácil adicionar novos parsers sem modificar código existente
- [x] Processamento em background (Sidekiq + Redis)
- [x] Interface web com 3 telas (Upload, Clientes, Logs)
- [x] Testes automatizados com RSpec (118 testes passando)
- [x] Docker Compose para ambiente completo
- [x] README com instruções de uso
- [x] Logs persistentes e limpeza automática
- [x] Tratamento de erros adequado
- [x] ActiveStorage para arquivos .eml
- [x] Bootstrap para UI responsiva

---

## Autor

**Jefferson Araujo**

- GitHub: [@JeffDev17](https://github.com/JeffDev17)
- Email: jefferson.dev.araujo@gmail.com

---

**Desenvolvido usando Ruby on Rails**
