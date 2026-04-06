-- ==============================================================
-- Migração v2: SaaS Multi-Tenant - Controle de Status
-- Execute no SQL Editor do Supabase:
-- https://supabase.com/dashboard/project/ezipzglqpczlbrweekwj/sql/new
-- ==============================================================

-- 1. Adicionar colunas de controle na tabela existente
ALTER TABLE dados_cliente
  ADD COLUMN IF NOT EXISTS status_atendimento TEXT DEFAULT 'bot',
  ADD COLUMN IF NOT EXISTS ultima_interacao TIMESTAMPTZ DEFAULT now(),
  ADD COLUMN IF NOT EXISTS metadados JSONB DEFAULT '{}';

-- 2. Criar view 'pacientes' para compatibilidade com a nova arquitetura SaaS
CREATE OR REPLACE VIEW pacientes AS
  SELECT
    id,
    telefone,
    nomewpp AS nome,
    status_atendimento,
    ultima_interacao,
    metadados,
    created_at
  FROM dados_cliente;

-- 3. Função para ativar transbordo humano (usada pelo handoff_protocol)
CREATE OR REPLACE FUNCTION set_status_humano(p_telefone TEXT)
RETURNS void AS $$
BEGIN
  UPDATE dados_cliente
  SET
    status_atendimento = 'humano',
    ultima_interacao = now()
  WHERE telefone = p_telefone;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 4. Função para retornar ao bot (quando humano termina atendimento)
CREATE OR REPLACE FUNCTION set_status_bot(p_telefone TEXT)
RETURNS void AS $$
BEGIN
  UPDATE dados_cliente
  SET
    status_atendimento = 'bot',
    ultima_interacao = now()
  WHERE telefone = p_telefone;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. Índice para acelerar buscas por telefone
CREATE INDEX IF NOT EXISTS idx_dados_cliente_telefone ON dados_cliente(telefone);
CREATE INDEX IF NOT EXISTS idx_dados_cliente_status ON dados_cliente(status_atendimento);
