# StudyMind

Sistema de estudos: dashboard de desempenho, simulado com questões, flashcards, guias de estudo por matéria, lista de tarefas e chat com IA.

## Funcionalidades

- **Dashboard:** desempenho geral, questões e flashcards do dia, dias de sequência, progresso por matéria e o painel **"Revisar hoje"** com as matérias em que você errou algo desde ontem.
- **Matérias:** guias completos com explicações, exemplos resolvidos e pegadinhas comuns em provas (Física, Matemática, Química, Biologia, Português, História, Geografia e Filosofia).
- **Simulado:** questões por matéria, com correção na hora.
- **Flashcards:** os cartões que você erra voltam mais vezes.
- **Chat com IA:** tira dúvidas sobre qualquer matéria (Groq na nuvem ou Ollama no computador).
- **Conta de usuário:** cadastro, login, login com Google e recuperação de senha por e-mail.
- **Modo escuro.**

## Tecnologias

- **Backend:** Python + Flask
- **Banco de dados:** MySQL 8 no computador ou PostgreSQL no [Supabase](https://supabase.com) (bibliotecas PyMySQL e psycopg)
- **Hospedagem:** [Netlify](https://www.netlify.com) (páginas) + [Render](https://render.com) (servidor Python)
- **Frontend:** HTML, CSS e JavaScript puro
- **IA:** [Groq](https://console.groq.com) (nuvem) ou [Ollama](https://ollama.com) (local)

## O que você precisa instalar

- [Python 3.10 ou mais novo](https://www.python.org/downloads/) (na instalação, marque **"Add Python to PATH"**)
- [MySQL 8](https://dev.mysql.com/downloads/installer/) (o MySQL Workbench ajuda a ver o banco)
- [Git](https://git-scm.com/downloads), para baixar o projeto

## Como rodar no seu computador

### 1. Baixe o projeto

```bash
git clone <link-do-repositorio>
cd <pasta-do-projeto>
```

### 2. Instale as dependências do Python

Crie um ambiente virtual e instale as bibliotecas:

```bash
python -m venv .venv
```

Ative o ambiente virtual:

- **Windows:** `.venv\Scripts\activate`
- **Mac/Linux:** `source .venv/bin/activate`

Depois instale:

```bash
pip install -r requirements.txt
```

### 3. Crie o banco de dados

O arquivo [`database/studymind.sql`](database/studymind.sql) cria o banco `StudyMind` com todas as tabelas, vazias.

- **MySQL Workbench:** *File → Open SQL Script*, escolha `database/studymind.sql` e clique no raio (⚡) para executar.
- **Terminal:**
  ```bash
  mysql -u root -p < database/studymind.sql
  ```

### 4. Configure as senhas e chaves

Copie o arquivo de exemplo:

- **Windows:** `copy backend\.env.example backend\.env`
- **Mac/Linux:** `cp backend/.env.example backend/.env`

Abra o `backend/.env` e preencha pelo menos estes dois campos:

| Campo | O que colocar |
|---|---|
| `DB_PASSWORD` | A senha do usuário `root` do seu MySQL |
| `SECRET_KEY` | Uma chave aleatória. Gere uma com `python -c "import secrets; print(secrets.token_hex(32))"` |

Os outros campos são opcionais. O site funciona sem eles, só sem o recurso correspondente:

| Campo | Para que serve | Onde conseguir |
|---|---|---|
| `GROQ_API_KEY` | Chat com IA rápido, na nuvem | [console.groq.com/keys](https://console.groq.com/keys) (grátis) |
| `SMTP_USUARIO` e `SMTP_SENHA` | Enviar o código de "Esqueci minha senha" | Um Gmail com [senha de app](https://myaccount.google.com/apppasswords) |
| `GOOGLE_CLIENT_ID` e `GOOGLE_CLIENT_SECRET` | Botão "Entrar com Google" | [Google Cloud Console](https://console.cloud.google.com/apis/credentials) → criar "ID do cliente OAuth" |

> ⚠️ O arquivo `.env` tem senhas e **nunca** deve ir para o GitHub. Ele já está no `.gitignore`.

### 5. Inicie o servidor

```bash
cd backend
python study.py
```

Abra **http://localhost:5000** no navegador e crie uma conta.

## Publicar na internet (Netlify + Supabase + Render)

O site publicado usa três serviços gratuitos, cada um com uma função:

| Serviço | Função |
|---|---|
| **Supabase** | Banco de dados PostgreSQL na nuvem |
| **Render** | Roda o servidor Python (`backend/study.py`) |
| **Netlify** | Endereço do site: entrega as páginas e repassa o resto para o Render |

```
navegador → Netlify (CSS, JS, imagens) → Render (login, dashboard, chat) → Supabase (dados)
```

### 1. Banco de dados no Supabase

1. Crie um projeto em [supabase.com](https://supabase.com). Guarde a **senha do banco** que você escolher.
2. No projeto, abra **SQL Editor → New query**, cole o conteúdo de [`database/studymind-postgres.sql`](database/studymind-postgres.sql) e clique em **Run**.
3. Clique em **Connect** (no topo) → **Session pooler** e copie o endereço `postgresql://...`. Troque `[YOUR-PASSWORD]` pela senha do banco. Esse é o seu `DATABASE_URL`.

> Para levar as contas e o histórico do MySQL do computador para o Supabase, coloque a `DATABASE_URL` no `backend/.env` e rode `python database/migrar_mysql_para_postgres.py`.

### 2. Servidor no Render

1. Em [render.com](https://render.com), clique em **New → Blueprint** e escolha este repositório. O Render lê o arquivo [`render.yaml`](render.yaml).
2. Preencha as variáveis pedidas: `DATABASE_URL` (do passo 1) e, se quiser, `GROQ_API_KEY`, `SMTP_USUARIO`, `SMTP_SENHA`, `GOOGLE_CLIENT_ID` e `GOOGLE_CLIENT_SECRET`. Deixe `SITE_URL` para o passo 4.
3. Quando terminar, copie o endereço do servidor (ex.: `https://studymind.onrender.com`). Abrir `.../saude` deve mostrar `{"banco": true, "ok": true}` (`"banco": false` quer dizer que o servidor não conseguiu falar com o banco).

### 3. Site no Netlify

1. Em [app.netlify.com](https://app.netlify.com), clique em **Add new site → Import an existing project** e escolha este repositório. As configurações já vêm do [`netlify.toml`](netlify.toml).
2. Em **Site configuration → Environment variables**, crie `BACKEND_URL` com o endereço do Render (passo 2).
3. Em **Deploys**, clique em **Trigger deploy → Deploy site**.

### 4. Ligando tudo

1. No Render, preencha `SITE_URL` com o endereço do Netlify (ex.: `https://studymind.netlify.app`).
2. Para o login com Google, cadastre no Google Cloud: `https://SEU-SITE.netlify.app/login/google/callback`.

> **Plano gratuito do Render:** depois de 15 minutos sem uso, o servidor "dorme". O primeiro acesso depois disso pode demorar cerca de 1 minuto (o Netlify pode mostrar um erro; é só recarregar a página).

## Chat com IA sem a Groq (opcional)

Sem `GROQ_API_KEY`, o chat usa o Ollama instalado no próprio computador (é mais lento):

1. Instale o [Ollama](https://ollama.com/download).
2. Baixe o modelo: `ollama pull llama3.2`
3. Deixe o Ollama aberto enquanto usa o site.

## Login com Google

No Google Cloud Console, em **"URIs de redirecionamento autorizados"**, cadastre:

```
http://localhost:5000/login/google/callback
http://127.0.0.1:5000/login/google/callback
```

Se o site for aberto por outro endereço (por exemplo, um link público), esse endereço também precisa ser cadastrado: `https://SEU-LINK/login/google/callback`.

Enquanto o app do Google estiver em modo **"Teste"**, só os e-mails cadastrados em *Tela de consentimento OAuth → Usuários de teste* conseguem entrar.

## Problemas comuns

| Problema | Solução |
|---|---|
| "Não foi possível conectar ao banco de dados" | Confira a `DB_PASSWORD` no `.env` e se o serviço do MySQL está ligado. |
| `Unknown database 'StudyMind'` | Rode o arquivo `database/studymind.sql` (passo 3). |
| A página fica carregando para sempre | Pode haver outro servidor antigo na porta 5000. Feche todos os terminais com `python study.py` e inicie de novo. |
| `ModuleNotFoundError: No module named 'flask'` | Ative o ambiente virtual e rode `pip install -r requirements.txt`. |
| Login com Google: "solicitação inválida" | O endereço de retorno não está cadastrado no Google Cloud (veja "Login com Google"). |

## Estrutura do projeto

```
backend/
  study.py              # servidor Flask: páginas, login e rotas da API
  .env.example          # modelo das configurações (copie para .env)
database/
  studymind.sql         # estrutura do banco MySQL (computador)
  studymind-postgres.sql # estrutura do banco PostgreSQL (Supabase)
  migrar_mysql_para_postgres.py # copia os dados do MySQL para o Supabase
frontend/
  html/                 # páginas: login, cadastro e sistema
  css/
    sistema.css         # estilos do sistema
    materias.css        # estilos dos guias de estudo
    tema-escuro.css     # cores do modo escuro
    responsivo.css      # layout para celular e tablet
  js/
    sistema.js          # simulado, flashcards, tarefas e chat
    dashboard.js        # cartões do dashboard e "Revisar hoje"
    questoes.js         # banco de questões do simulado
    flashcards.js       # banco de flashcards
    materias.js         # guias de Exatas e Natureza
    materias-humanas.js # guias de Humanas e Linguagens
    materias-extras.js  # tópicos extras de todas as matérias
    guias.js            # monta as telas dos guias
    tema.js             # botão de modo escuro
    menu-mobile.js      # menu ☰ no celular
requirements.txt        # bibliotecas do Python
netlify.toml            # configuração do Netlify
netlify-build.sh        # liga o Netlify ao servidor do Render
render.yaml             # configuração do servidor no Render
```

## Banco de dados

| Tabela | O que guarda |
|---|---|
| `login` | Contas (nome, e-mail e hash da senha) |
| `deveres` | Tarefas da lista "Minhas tarefas" |
| `resultados_questoes` | Cada questão respondida no simulado (acertou ou não) |
| `flashcards_revisados` | Cada flashcard avaliado ("Sabia!" ou "Preciso revisar") |
| `recuperacao_senha` | Códigos temporários de "Esqueci minha senha" |

Todas as tabelas se ligam à tabela `login` pelo campo `usuario_id`. Quando uma conta é apagada, os dados dela são apagados junto.
