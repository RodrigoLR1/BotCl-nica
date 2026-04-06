-- Tabela para gerenciar as configurações das Clínicas (Tenants)
CREATE TABLE IF NOT EXISTS clinicas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nome TEXT NOT NULL,
  system_prompt TEXT, -- Prompt customizado com a especialidade e regras
  telefone_oficial TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Tabela para Cadastro de Pacientes vinculado ao WhatsApp
CREATE TABLE IF NOT EXISTS pacientes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  clinica_id uuid REFERENCES clinicas(id),
  telefone TEXT NOT NULL,
  nome TEXT,
  status_atendimento TEXT DEFAULT 'bot', -- 'bot' ou 'humano'
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(clinica_id, telefone)
);

-- Tabela de Agendamentos
CREATE TABLE IF NOT EXISTS agendamentos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  clinica_id uuid REFERENCES clinicas(id),
  paciente_id uuid REFERENCES pacientes(id),
  event_id TEXT, -- ID do Google Calendar
  data_hora TIMESTAMPTZ NOT NULL,
  status TEXT DEFAULT 'pendente', -- confirmacao
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Enable RLS (Row Level Security) and Policies - (Best practices for Multi-tenant)
-- Altera permissões para anon e service_role caso a API seja usada
ALTER TABLE clinicas ENABLE ROW LEVEL SECURITY;
ALTER TABLE pacientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE agendamentos ENABLE ROW LEVEL SECURITY;

-- Exemplo simples de RLS para o Service Role acessar tudo:
CREATE POLICY "Enable ALL for service_role" ON clinicas FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "Enable ALL for service_role" ON pacientes FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "Enable ALL for service_role" ON agendamentos FOR ALL USING (auth.role() = 'service_role');
