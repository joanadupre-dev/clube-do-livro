# O Clube Garotas Legais que Leem

Site do clube do livro: votação de gênero e de livro, sugestões, página do mês com convite e votação do dia do encontro, notas de 1 a 5 estrelas, comentários (com aviso de spoiler), estante com a média de cada livro e uma página para cada participante.

Cada participante entra com a **senha do clube** e escolhe o próprio nome. A moderadora entra pelo **link secreto** com a **senha da moderadora**.

## Como colocar no ar (uma vez só, uns 15 minutos)

### 1. Criar o banco de dados no Supabase (grátis)
1. Crie uma conta em https://supabase.com e clique em **New project**. Escolha um nome (ex.: `clube-do-livro`), uma senha qualquer para o banco e a região **South America (São Paulo)**.
2. Quando o projeto estiver pronto, abra **SQL Editor** > **New query**.
3. Abra o arquivo `supabase.sql` deste repositório, copie tudo e cole lá.
4. **No final do texto, troque `SENHA-DO-CLUBE` e `SENHA-DA-MODERADORA`** pelas senhas que vocês vão usar.
5. Clique em **Run**. Deve aparecer "Success".

### 2. Ligar o site ao banco
1. No Supabase, vá em **Project Settings** > **API** (ou **Data API** / **API Keys**).
2. Copie a **Project URL** e a chave **anon public** (ou **publishable**).
3. No GitHub, abra o arquivo `config.js`, clique no lápis para editar e cole os dois valores no lugar de `COLE_AQUI_...`. Salve com **Commit changes**.

A chave anon é feita para ficar pública: sem a senha do clube ela não lê nem grava nada.

### 3. Publicar no GitHub Pages
1. No repositório, vá em **Settings** > **General** e, lá embaixo em "Danger Zone", clique em **Change visibility** > **Public** (o Pages gratuito só funciona em repositório público).
2. Vá em **Settings** > **Pages**, em "Branch" escolha `main` e `/ (root)` e clique em **Save**.
3. Em um ou dois minutos o site aparece em `https://joanadupre-dev.github.io/clube-do-livro/`.

### 4. Mandar os links
- Para o clube: o endereço do site e a senha do clube.
- Só para a moderadora: o endereço com o final do link secreto, que está em `config.js` (`linkModeracao`), por exemplo `https://joanadupre-dev.github.io/clube-do-livro/#moderacao-xxxx`, e a senha da moderadora.

O link da moderação não aparece no menu, mas quem abrir o `config.js` num repositório público consegue vê-lo. O que protege de verdade é a senha da moderadora.

## Trocar as senhas
No Supabase, em **SQL Editor**, rode só o último bloco do `supabase.sql` com as senhas novas.

## Como funciona
- `index.html`: o site inteiro.
- `config.js`: endereço do Supabase e link secreto da moderação.
- `supabase.sql`: tabelas e funções do banco. Ninguém acessa as tabelas direto: toda leitura e gravação passa por funções que conferem a senha. Só a senha da moderadora cria meses, abre e fecha votações e edita o livro e o convite.
- Como não há login individual, alguém que saiba a senha do clube poderia votar usando o nome de outra pessoa. Foi a escolha do clube por ser mais simples.
