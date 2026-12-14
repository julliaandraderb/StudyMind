-- =====================================================
-- StudyMind · estrutura do banco de dados (PostgreSQL / Supabase)
--
-- Cria todas as tabelas, sem nenhum dado.
-- Como usar no Supabase:
--   painel do projeto → SQL Editor → New query → cole este arquivo → Run
--
-- (Para MySQL no computador, use o arquivo studymind.sql.)
-- =====================================================

-- -----------------------------------------------------
-- Contas de usuário
-- "senha" guarda o hash da senha (nunca a senha em texto).
-- Contas criadas pelo login com Google também ficam aqui.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS login (
    id     SERIAL       PRIMARY KEY,
    nome   VARCHAR(100) NULL,
    email  VARCHAR(100) NOT NULL UNIQUE,
    senha  VARCHAR(200) NOT NULL
);

-- -----------------------------------------------------
-- "Minhas tarefas" do menu lateral
-- Cada conta não pode ter duas tarefas com o mesmo nome.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS deveres (
    id          SERIAL       PRIMARY KEY,
    usuario_id  INT          NULL REFERENCES login (id) ON DELETE CASCADE,
    obrigacoes  VARCHAR(200) NOT NULL,
    concluida   BOOLEAN      NOT NULL DEFAULT FALSE,
    CONSTRAINT tarefa_por_usuario UNIQUE (usuario_id, obrigacoes)
);

-- -----------------------------------------------------
-- Cada questão respondida no simulado
-- Usada no desempenho, no progresso por matéria e no "Revisar hoje".
-- As datas são gravadas pelo servidor no horário de Brasília.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS resultados_questoes (
    id             SERIAL       PRIMARY KEY,
    usuario_id     INT          NOT NULL REFERENCES login (id) ON DELETE CASCADE,
    materia        VARCHAR(100) NOT NULL,
    acertou        BOOLEAN      NOT NULL,
    data_resposta  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS resultados_por_usuario ON resultados_questoes (usuario_id, data_resposta);

-- -----------------------------------------------------
-- Cada flashcard avaliado ("Sabia!" ou "Preciso revisar")
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS flashcards_revisados (
    id            SERIAL       PRIMARY KEY,
    usuario_id    INT          NOT NULL REFERENCES login (id) ON DELETE CASCADE,
    cartao        VARCHAR(100) NOT NULL,
    materia       VARCHAR(50)  NOT NULL,
    sabia         BOOLEAN      NOT NULL,
    data_revisao  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS flashcards_por_usuario ON flashcards_revisados (usuario_id, data_revisao);

-- -----------------------------------------------------
-- Códigos de "Esqueci minha senha" enviados por e-mail
-- "codigo" guarda o hash do código; ele expira e só pode ser usado uma vez.
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS recuperacao_senha (
    id          SERIAL       PRIMARY KEY,
    usuario_id  INT          NOT NULL REFERENCES login (id) ON DELETE CASCADE,
    codigo      VARCHAR(255) NOT NULL,
    expiracao   TIMESTAMP    NOT NULL,
    usado       BOOLEAN      NOT NULL DEFAULT FALSE
);
CREATE INDEX IF NOT EXISTS recuperacao_por_usuario ON recuperacao_senha (usuario_id);

-- -----------------------------------------------------
-- Segurança do Supabase
-- O site acessa o banco só pelo servidor (com a senha do banco). Ligar o RLS
-- sem nenhuma regra bloqueia o acesso pela API pública do Supabase, para que
-- ninguém consiga ler as contas usando a chave "anon" do projeto.
-- -----------------------------------------------------
ALTER TABLE login                ENABLE ROW LEVEL SECURITY;
ALTER TABLE deveres              ENABLE ROW LEVEL SECURITY;
ALTER TABLE resultados_questoes  ENABLE ROW LEVEL SECURITY;
ALTER TABLE flashcards_revisados ENABLE ROW LEVEL SECURITY;
ALTER TABLE recuperacao_senha    ENABLE ROW LEVEL SECURITY;
