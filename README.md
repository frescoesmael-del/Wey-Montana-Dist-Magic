# WEY MONTANA DIST MAGIC

Plataforma musical para artistas, produtores e equipas, com foco em criação, preparação de lançamentos e comunidade.

## Primeira versão
- Interface responsiva para iPhone, Android e PC.
- Navegação entre Início, Estúdio IA, Distribuição, Comunidade e Painel.
- Formulário inicial para preparar lançamentos Single, EP e Álbum.
- Identidade visual premium em preto e dourado.
- Preparação para instalação como aplicação web (PWA).

## Executar
A versão inicial é uma aplicação web estática: abre `index.html` num navegador ou publica o repositório com GitHub Pages.

## Estado técnico
Esta entrega é o frontend inicial. Autenticação, base de dados, uploads de áudio, geração musical por IA, pagamentos em Kz e distribuição para serviços de streaming ainda não estão ligados. A distribuição comercial exige integração e acordo com um parceiro/agregador. Não recolher dados sensíveis nem pagamentos nesta versão de demonstração.

## Próximas etapas
1. Backend, contas e perfis com permissões.
2. Armazenamento seguro de ficheiros e submissão de áudio/capas.
3. Integração com serviços de IA.
4. Integração de pagamentos e parceiro de distribuição.


## Etapa 2 — contas e estrutura inicial do backend

Foram adicionados:
- `auth.html`: ecrã de entrar, criar conta e recuperar palavra-passe.
- `supabase-config.js`: modelo para configurar a URL e a chave pública do Supabase.
- `supabase/schema.sql`: tabelas iniciais de perfis e submissões, com Row Level Security (RLS).

### Ativar a autenticação
1. Cria um projeto em https://supabase.com/.
2. Em **Project Settings → API**, copia a Project URL e a chave anon/publishable.
3. Edita `supabase-config.js` e substitui os dois valores de exemplo.
4. No **SQL Editor** do Supabase, executa o conteúdo de `supabase/schema.sql`.
5. Em **Authentication → URL Configuration**, configura o URL do site e os URLs de redirecionamento permitidos.
6. Abre `auth.html` para testar o registo e o início de sessão.

**Segurança:** nunca coloques a chave `service_role` no navegador nem no GitHub. Usa apenas a chave pública anon/publishable com RLS ativa. A área de administração, pagamentos, uploads e distribuição ainda exigem backend seguro e integrações próprias.

Esta etapa prepara o código, mas não ativa contas até ligares o teu projeto Supabase e configurares os valores reais.
