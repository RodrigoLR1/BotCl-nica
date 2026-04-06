# Guia de Deploy - SaaS Automação para Clínicas (Multi-Tenant)

Este projeto foi reestruturado para ser um **SaaS Multi-Tenant** focado em clínicas, utilizando o **Gemini 2.5 Pro** via n8n e **Supabase** como banco de dados.

## 1. Banco de Dados (Supabase)
As tabelas foram definidas no arquivo `db/schema.sql`.

**Passo a passo para setup do Banco:**
1. Acesse o [SQL Editor no Supabase](https://supabase.com/dashboard/project/ezipzglqpczlbrweekwj/sql/new).
2. Copie o conteúdo do arquivo `db/schema.sql`.
3. Cole no editor e clique em **Run**. Isso criará as tabelas `clinicas`, `pacientes` e `agendamentos` com as regras de Row Level Security (RLS).

## 2. Configurando o n8n
O novo fluxo estruturado está no arquivo `bot_saas.json`.

**Passo a passo no n8n:**
1. No seu n8n, vá em **Workflows** -> **Import from File**.
2. Selecione o arquivo `bot_saas.json`.
3. Você precisará configurar as seguintes credenciais nos nós que aparecerem em vermelho:
   - **Google Gemini API**: Insira sua chave gerenciada no Google AI Studio (presente no `.env`).
   - **Postgres (Para a Memória Chat)**: Utilize a string `DATABASE_URL` do `.env`.
   - **Redis**: Configure a conexão com o Redis para habilitar o Buffer anti-picotamento.
   - **Supabase API (Tools)**: Insira a URL e a `SERVICE_ROLE_KEY` (ambas no `.env`) nos nós de gerenciar leads e transbordo.

## 3. Sub-Workflows (Abstração de Mensageria)
O novo JSON abstrai o envio da mensagem. Você precisará de um segundo Workflow apenas para receber o payload final e enviar para a **Evolution API** ou **WhatsApp Cloud API**.
- Crie um novo workflow com gatilho "Execute Workflow Trigger".
- Adicione o nó da "Evolution API" e mapeie o texto recebido.
- Pegue o ID desse novo workflow e cole no nó final "Sub-Workflow (Envio de MSG)" no workflow principal.

## 4. Repositório (Git)
O código já está configurado para o repositório `https://github.com/RodrigoLR1/BotCl-nica.git`. 

As chaves do Supabase e do Gemini foram isoladas em um arquivo `.env` (ignorado pelo git para sua segurança). **Nunca versione o `.env`**.
