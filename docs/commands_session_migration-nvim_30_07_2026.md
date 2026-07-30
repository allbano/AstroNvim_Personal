# Comandos executados na sessão de migração do Neovim

Data da sessão: **30 de julho de 2026**  
Diretório de trabalho: `/home/albano/.config/nvim`

## Escopo deste registro

Este documento consolida os comandos de terminal e comandos headless do
Neovim executados durante a migração para AstroNvim v6, a remoção de
AstroCommunity e Plenary, os testes das substituições e a restauração do
`transparent.nvim`.

Para evitar repetições:

- comandos idênticos executados mais de uma vez aparecem somente uma vez;
- testes que usaram o mesmo comando e mudaram apenas o arquivo ou o servidor
  estão agrupados em tabelas;
- sequências de inspeção com vários `sed`, `rg`, `find` ou `jq` foram
  consolidadas pelo objetivo da inspeção;
- os scripts e fixtures em `/tmp` foram criados pela ferramenta de patch, não
  por comandos de shell como `cat` ou redirecionamentos;
- chamadas da ferramenta de patch e consultas web não são comandos de terminal
  e, portanto, são registradas separadamente no final.

## 1. Inspeção do repositório e do estado do Git

### Listar arquivos relevantes

```sh
rg --files -g '*.lua' -g '*.json' -g '*.toml' -g '*.md' -g '.gitignore' | sort
```

Finalidade: levantar os arquivos de configuração e documentação que faziam
parte do repositório.

O que verificava: estrutura atual, arquivos Lua ativos, lockfile, regras de
lint e documentação disponível.

### Verificar o worktree

```sh
git status --short
```

Finalidade: acompanhar arquivos modificados, adicionados e removidos.

O que verificava: se os testes ou a migração haviam alterado arquivos fora do
escopo esperado.

### Resumir o tamanho do diff

```sh
git diff --stat
```

Finalidade: mostrar a quantidade de linhas e arquivos afetados.

O que verificava: dimensão final da migração e presença das exclusões de
`neo-tree.lua` e `none-ls.lua`.

### Conferir a presença de comentários nos módulos Lua

```sh
for file in $(rg --files -g '*.lua' | sort); do
  printf '%s comments=' "$file"
  rg -c -- '^\s*--' "$file" || true
done
```

Finalidade: conferir se todos os módulos Lua possuíam comentários explicando
sua responsabilidade, conforme solicitado.

### Validar espaços, finais de linha e conflitos do patch

```sh
git diff --check
```

Finalidade: executar a verificação estrutural do diff.

O que verificava: whitespace inválido, marcadores de conflito e outros
problemas que impediriam um commit limpo.

### Inspecionar o histórico da transparência

```sh
git log --all --oneline -- lua/plugins/transparent.lua lua/plugins/tokyonight.lua | head -20
```

```sh
git show HEAD^:lua/plugins/transparent.lua
```

```sh
git show 2a4ca91 -- lua/plugins/transparent.lua lua/plugins/tokyonight.lua docs/migration_v5_to_v6.md
```

```sh
git show c88971f:lua/plugins/transparent.lua
```

Finalidade: recuperar a configuração anterior e descobrir por que o plugin
havia sido removido.

O que verificava: opções antigas, referências ao Neo-tree, configuração do
TokyoNight e comandos que precisavam ser preservados.

## 2. Pesquisa de referências e dependências

### Procurar Plenary, AstroCommunity e plugins substituídos

```sh
rg -n 'plenary|none-ls|mason-null|neo-tree|todo-comments|window-picker|AstroCommunity|astrocommunity|nvim-cmp' . --glob '!.git/**'
```

Finalidade: localizar referências operacionais ou documentais às dependências
removidas.

O que verificava: imports, specs, chamadas `require`, entradas no lockfile e
menções históricas nos documentos.

### Investigar `nvim-window-picker`

```sh
rg -n 'nvim-window-picker|window-picker' \
  /home/albano/.local/share/nvim/lazy/AstroNvim/lua \
  /home/albano/.config/nvim/lua \
  /home/albano/.config/nvim/lazy-lock.json
```

```sh
rg -n 'window%-picker|window-picker|window_picker' \
  /home/albano/.local/share/nvim/lazy/AstroNvim/lua \
  /home/albano/.local/share/nvim/lazy \
  --glob '*.lua' \
  --glob '!nvim-window-picker/**' \
  --glob '!neo-tree.nvim/**' \
  --glob '!lazy.nvim/**'
```

Finalidade: determinar por que o plugin continuava instalado após a remoção do
Neo-tree.

O que verificava: consumidores reais e o spec padrão independente fornecido
pelo AstroNvim.

### Inspecionar specs padrão do AstroNvim

```sh
sed -n '1,220p' /home/albano/.local/share/nvim/lazy/AstroNvim/lua/astronvim/plugins/window-picker.lua
```

```sh
find /home/albano/.local/share/nvim/lazy/AstroNvim/lua/astronvim/plugins \
  -maxdepth 1 -type f -printf '%f\n' | sort
```

```sh
sed -n '1,240p' lua/lazy_setup.lua
```

Finalidade: entender como o AstroNvim v6 compunha o grafo padrão.

O que verificava: imports automáticos, specs opcionais, plugins carregados pelo
core e precedência dos overrides locais.

### Inspecionar APIs utilizadas pelas substituições

```sh
rg -n 'get_namespace' /home/albano/.local/share/nvim/lazy/nvim-lint/lua
```

```sh
rg -n 'function M.reveal|explorer.reveal|function.*reveal|is_focused' \
  /home/albano/.local/share/nvim/lazy/snacks.nvim/lua/snacks/explorer* \
  /home/albano/.local/share/nvim/lazy/snacks.nvim/lua/snacks/picker
```

```sh
rg -n 'format_on_save|default_format_opts|formatters_by_ft' \
  /home/albano/.local/share/nvim/lazy/conform.nvim/lua/conform/init.lua
```

```sh
rg -n 'ns_id|namespace|nvim_create_namespace|get_matches' \
  /home/albano/.local/share/nvim/lazy/mini.hipatterns/lua/mini/hipatterns.lua
```

Finalidade: confirmar que a implementação usava APIs públicas e existentes.

O que verificava: namespaces de diagnóstico, abertura/revelação do Explorer,
configuração do Conform e consulta aos matches de `mini.hipatterns`.

## 3. Inspeção de arquivos durante a implementação

Os seguintes formatos de comando foram usados para revisar arquivos completos
ou trechos específicos:

```sh
sed -n '1,280p' lua/plugins/conform.lua
sed -n '1,320p' lua/plugins/nvim-lint.lua
sed -n '1,320p' lua/plugins/snacks.lua
sed -n '1,320p' lua/plugins/todo.lua
sed -n '1,300p' lua/plugins/astrolsp.lua
sed -n '1,240p' lua/plugins/disabled.lua
sed -n '1,280p' README.md
sed -n '1,270p' docs/migration_v5_to_v6.md
sed -n '1,260p' docs/updates_plenary_features.md
```

Finalidade: revisar o código e os documentos antes e depois de cada alteração.

O que verificava: comentários, comportamento dos atalhos, configurações
obsoletas, coerência documental e ausência de código inativo.

Para obter referências com números de linha, também foi usado:

```sh
nl -ba docs/updates_plenary_features.md | sed -n '1,230p'
nl -ba lua/plugins/conform.lua | sed -n '1,190p'
nl -ba lua/plugins/nvim-lint.lua | sed -n '1,180p'
nl -ba lua/plugins/snacks.lua | sed -n '1,150p'
nl -ba lua/plugins/todo.lua | sed -n '1,160p'
nl -ba lua/plugins/transparent.lua | sed -n '1,160p'
nl -ba lua/plugins/tokyonight.lua | sed -n '1,100p'
```

Finalidade: preparar links locais precisos e conferir a versão final dos
arquivos.

## 4. Validação e manutenção do `lazy-lock.json`

### Validar o JSON

```sh
jq empty lazy-lock.json
```

Finalidade: confirmar que o lockfile continuava sendo JSON válido após a
remoção manual de entradas órfãs.

### Contar plugins fixados

```sh
jq 'length' lazy-lock.json
```

Finalidade: contar os plugins presentes no lockfile.

O que verificava: redução inicial para 43 plugins e estado final com 44 após a
restauração do `transparent.nvim`.

### Listar entradas relacionadas à migração

```sh
jq -r 'keys[]' lazy-lock.json | sort |
  rg 'conform|hipatterns|plenary|none-ls|mason-null|neo-tree|todo-comments|window-picker|transparent'
```

Finalidade: verificar rapidamente as inclusões e remoções relevantes.

O que verificava: presença de Conform, `mini.hipatterns` e
`transparent.nvim`; ausência de Plenary e dos consumidores substituídos.

### Inspecionar a revisão do plugin de transparência

```sh
jq -r '."transparent.nvim"' lazy-lock.json
```

Finalidade: confirmar que o plugin restaurado foi fixado.

Resultado observado: commit
`e00ca1cf09caef575edf8da7e5a8b9193893b4c7`.

## 5. Instalação, atualização e limpeza de plugins

### Atualizar o grafo e remover órfãos

```sh
XDG_STATE_HOME=/tmp/codex-nvim-plenary-state \
XDG_CACHE_HOME=/tmp/codex-nvim-plenary-cache \
NVIM_LOG_FILE=/tmp/codex-nvim-plenary.log \
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+Lazy! update" \
  "+Lazy! clean" \
  "+qa!"
```

Finalidade: instalar Conform e `mini.hipatterns`, atualizar as revisões e
remover os plugins substituídos.

O que verificava: resolução completa do novo grafo sem solicitar uma
instalação isolada.

### Executar somente a limpeza

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+Lazy! clean" \
  "+qa!"
```

Finalidade: remover diretórios órfãos que ainda existiam fisicamente.

O que verificava: exclusão de `none-ls.nvim`, `mason-null-ls.nvim`,
`neo-tree.nvim`, `todo-comments.nvim`, `plenary.nvim` e
`nvim-window-picker`.

### Procurar atualizações pendentes

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+Lazy! check" \
  "+qa!"
```

Finalidade: buscar o estado remoto dos plugins sem alterar suas revisões.

O que verificava: erros de fetch, worktrees inválidos ou atualizações ainda
pendentes após a migração.

### Restaurar `transparent.nvim`

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+Lazy! update transparent.nvim" \
  "+qa!"
```

Finalidade: baixar `xiyaowong/transparent.nvim` diretamente e atualizar seu
lock.

O que verificava: instalação sem AstroCommunity e sem reintroduzir Plenary.

## 6. Verificação do grafo ativo do Lazy

### Conferir plugins presentes e ausentes

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local c=require('lazy.core.config'); \
  print('plugins='..vim.tbl_count(c.plugins)); \
  for _,n in ipairs({ \
    'plenary.nvim','none-ls.nvim','mason-null-ls.nvim', \
    'neo-tree.nvim','nvim-window-picker','todo-comments.nvim', \
    'conform.nvim','mini.hipatterns','transparent.nvim' \
  }) do \
    local p=c.plugins[n]; \
    print(n..'='..(p and ('enabled:'..tostring(p._.installed)) or 'absent')) \
  end" \
  "+qa!"
```

Finalidade: consultar o grafo efetivamente resolvido, e não apenas o lockfile.

O que verificava:

- Plenary e os plugins substituídos ausentes;
- Conform, `mini.hipatterns` e `transparent.nvim` presentes;
- 44 plugins ativos no estado final.

### Smoke test final do grafo

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local c=require('lazy.core.config'); \
  assert(vim.tbl_count(c.plugins)==44); \
  assert(c.plugins['transparent.nvim']); \
  assert(c.plugins['transparent.nvim']._.installed); \
  assert(c.plugins['plenary.nvim']==nil); \
  assert(c.plugins['astrocommunity']==nil); \
  print('TRANSPARENT_GRAPH=PASS plugins='..vim.tbl_count(c.plugins))" \
  "+qa!"
```

Finalidade: transformar as condições essenciais em assertions.

O que verificava: inicialização válida, quantidade final e ausência de
Plenary/AstroCommunity.

### Diagnosticar o reaparecimento de `nvim-window-picker`

```sh
stat -c '%n mtime=%y' \
  /home/albano/.local/share/nvim/lazy/nvim-window-picker
```

```sh
git -C /home/albano/.local/share/nvim/lazy/nvim-window-picker \
  log -1 --format='%H %ad' --date=iso-strict
```

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local p=require('lazy.core.config').plugins['nvim-window-picker']; \
  print('graph='..vim.inspect(p))" \
  "+qa!"
```

Finalidade: descobrir se o diretório reaparecido pertencia ao grafo ativo ou
era somente um órfão físico.

Resultado: o plugin não estava no grafo e o diretório era somente um órfão
físico.

Após `:Lazy clean`, uma inicialização normal foi testada com:

```sh
test ! -d /home/albano/.local/share/nvim/lazy/nvim-window-picker &&
echo 'after-clean=absent'

nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+qa!"

if test -d /home/albano/.local/share/nvim/lazy/nvim-window-picker; then
  echo 'after-start=PRESENT'
else
  echo 'after-start=absent'
fi
```

O que verificava: uma inicialização normal não reinstalava o plugin
desativado.

### Confirmar especificamente a remoção do Plenary

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local p=require('lazy.core.config').plugins['plenary.nvim']; \
  print('lazy_graph='..(p and 'present' or 'absent'))" \
  "+qa!"
```

```sh
if jq -e 'has("plenary.nvim")' lazy-lock.json >/dev/null; then
  echo 'lockfile=present'
else
  echo 'lockfile=absent'
fi
```

```sh
if test -d /home/albano/.local/share/nvim/lazy/plenary.nvim; then
  echo 'plugin_directory=present'
else
  echo 'plugin_directory=absent'
fi
```

Finalidade: confirmar a remoção em três níveis independentes.

O que verificava: grafo do Lazy, lockfile e instalação física.

## 7. Ferramentas fornecidas pelo Mason

### Localizar executáveis

```sh
for tool in stylua selene shellcheck sqlfluff rg; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '%s=%s\n' "$tool" "$(command -v "$tool")"
  else
    printf '%s=missing\n' "$tool"
  fi
done
```

```sh
find /home/albano/.local/share/nvim/mason/bin \
  -maxdepth 1 -type l -printf '%f -> %l\n' | sort |
  rg 'stylua|selene|shellcheck|sqlfluff|lua-language-server|rust-analyzer|vscode-json|yaml-language|taplo|marksman|sqls'
```

Finalidade: descobrir se as ferramentas estavam no `PATH` do shell ou somente
no diretório gerenciado pelo Mason.

O que verificava: motivo pelo qual Conform e `nvim-lint` precisavam carregar
Mason antes de iniciar executáveis.

## 8. Formatação, lint e validação estática

### Formatar o código Lua

```sh
/home/albano/.local/share/nvim/mason/bin/stylua lua
```

Finalidade: aplicar o formato configurado a todos os arquivos Lua.

### Conferir StyLua sem alterar arquivos

```sh
/home/albano/.local/share/nvim/mason/bin/stylua --check lua
```

Finalidade: garantir que nenhum arquivo Lua continuava fora do padrão.

### Executar Selene

```sh
/home/albano/.local/share/nvim/mason/bin/selene lua
```

Finalidade: executar análise estática da configuração.

Resultado observado: zero erros, zero avisos e zero erros de parse.

### Validar sintaxe com `luac`

```sh
find lua -type f -name '*.lua' -print0 | xargs -0 -n1 luac -p
```

Finalidade: compilar sintaticamente cada módulo sem executá-lo.

O que verificava: erros de sintaxe independentes do carregamento pelo Lazy.

### Validação estática final combinada

```sh
/home/albano/.local/share/nvim/mason/bin/stylua --check lua &&
/home/albano/.local/share/nvim/mason/bin/selene lua &&
find lua -type f -name '*.lua' -print0 | xargs -0 -n1 luac -p &&
jq empty lazy-lock.json &&
git diff --check
```

Finalidade: executar em uma única sequência as verificações obrigatórias antes
da entrega.

## 9. Criação dos projetos temporários de teste

Os diretórios foram criados com:

```sh
mkdir -p \
  /tmp/codex-nvim-feature-tests/lua_project \
  /tmp/codex-nvim-feature-tests/sql_project \
  /tmp/codex-nvim-feature-tests/shell_project \
  /tmp/codex-nvim-feature-tests/todo_project
```

```sh
mkdir -p \
  /tmp/codex-nvim-lsp-tests/lua \
  /tmp/codex-nvim-lsp-tests/json \
  /tmp/codex-nvim-lsp-tests/yaml \
  /tmp/codex-nvim-lsp-tests/toml \
  /tmp/codex-nvim-lsp-tests/sql \
  /tmp/codex-nvim-lsp-tests/markdown \
  /tmp/codex-nvim-lsp-tests/rust/src
```

Finalidade: isolar os testes funcionais do repositório.

O que verificava: comportamento por filetype, descoberta de raiz, presença de
`selene.toml`/`.sqlfluff` e inicialização dos sete LSPs.

Os arquivos dentro desses diretórios foram escritos pela ferramenta de patch.
Nenhum deles faz parte do repositório.

## 10. Testes funcionais do Conform

### Executar o harness funcional consolidado

Durante o desenvolvimento, um script temporário concentrou assertions do
grafo, lockfile, Conform, `nvim-lint`, Explorer, TODOs e AstroLSP:

```sh
XDG_STATE_HOME=/tmp/codex-nvim-plenary-state \
XDG_CACHE_HOME=/tmp/codex-nvim-plenary-cache \
NVIM_LOG_FILE=/tmp/codex-nvim-plenary.log \
nvim --headless -i NONE \
  "+lua dofile('/tmp/codex-nvim-feature-tests/verify_features.lua')" \
  "+qa!"
```

Uma segunda forma executou o script depois de `VimEnter`:

```sh
nvim --headless -i NONE \
  --cmd "autocmd VimEnter * ++once lua dofile('/tmp/codex-nvim-feature-tests/verify_features.lua')" \
  /tmp/codex-nvim-feature-tests/lua_project/format.lua
```

Finalidade: descobrir falhas de integração antes de dividir a validação em
processos independentes.

O que revelou:

- colisão entre `vim.g.autoformat` do AstroLSP e o estado inicialmente usado
  pelo Conform;
- necessidade de carregar Mason antes de iniciar formatadores e linters;
- testes feitos dentro do próprio `VimEnter` não eram adequados para eventos
  assíncronos de lint/LSP;
- necessidade de verificar mappings normalizados como `<Space>lf`.

Os testes finais foram então executados individualmente nas seções seguintes.

### Diagnosticar disponibilidade dos formatadores

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  require('lazy').load({plugins={'conform.nvim'}}); \
  local c=require('conform'); \
  print('stylua='..vim.fn.exepath('stylua')); \
  print('sqlfluff='..vim.fn.exepath('sqlfluff')); \
  print(vim.inspect(c.get_formatter_info('stylua',0)))" \
  "+qa!"
```

Finalidade: investigar por que o primeiro teste não encontrava os executáveis.

O que verificava: `PATH`, autocmd do Conform e informações do formatter.

### Formatar diretamente com a API

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local c=require('conform'); \
  vim.cmd('edit! /tmp/codex-nvim-feature-tests/lua_project/format.lua'); \
  local ok,err=c.format({async=false,lsp_format='never',timeout_ms=2000}); \
  print('ok='..tostring(ok)..' err='..vim.inspect(err)); \
  print(vim.inspect(vim.api.nvim_buf_get_lines(0,0,-1,false)))" \
  "+qa!"
```

Finalidade: separar o funcionamento do formatter do evento de salvamento.

O que verificava: execução direta do StyLua e aplicação das alterações ao
buffer.

### Testar formatação Lua no salvamento

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/format.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+write" \
  "+lua local lines=vim.api.nvim_buf_get_lines(0,0,-1,false); \
  print('FORMAT_RESULT='..vim.inspect(lines)); \
  assert(lines[1]=='local value = { first = 1, second = 2 }')" \
  "+qa!"
```

Finalidade: reproduzir o fluxo real após `VimEnter`.

O que verificava: carregamento preguiçoso por `BufWritePre`, disponibilidade
do StyLua pelo Mason e formatação automática.

### Testar formatação SQL no salvamento

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/sql_project/format.sql \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+write" \
  "+lua local lines=vim.api.nvim_buf_get_lines(0,0,-1,false); \
  print('SQL_FORMAT_RESULT='..vim.inspect(lines)); \
  assert(lines[1]~='select first_name,last_name from people where active=true;')" \
  "+qa!"
```

Finalidade: validar SQLFluff com uma raiz que possuía `.sqlfluff`.

O que verificava: descoberta do projeto, timeout e aplicação da formatação.

### Testar toggle por buffer

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/format.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local t=vim.fn.maparg('<Space>uf','n',false,true).callback; \
  assert(type(t)=='function'); \
  t(); \
  vim.api.nvim_buf_set_lines(0,0,-1,false,{ \
    'local value={first=1,second=2}','return value' \
  }); \
  vim.cmd('write'); \
  assert(vim.api.nvim_buf_get_lines(0,0,1,false)[1]=='local value={first=1,second=2}'); \
  t(); \
  vim.cmd('write'); \
  assert(vim.api.nvim_buf_get_lines(0,0,1,false)[1]=='local value = { first = 1, second = 2 }'); \
  print('CONFORM_TOGGLE=PASS')" \
  "+qa!"
```

Finalidade: confirmar que `<Leader>uf` desativava e reativava o
format-on-save somente para o buffer.

### Testar toggle global

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/format.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local t=vim.fn.maparg('<Space>uF','n',false,true).callback; \
  assert(type(t)=='function'); \
  t(); \
  vim.api.nvim_buf_set_lines(0,0,-1,false,{ \
    'local value={first=1,second=2}','return value' \
  }); \
  vim.cmd('write'); \
  assert(vim.api.nvim_buf_get_lines(0,0,1,false)[1]=='local value={first=1,second=2}'); \
  t(); \
  vim.cmd('write'); \
  assert(vim.api.nvim_buf_get_lines(0,0,1,false)[1]=='local value = { first = 1, second = 2 }'); \
  print('CONFORM_GLOBAL_TOGGLE=PASS')" \
  "+qa!"
```

Finalidade: validar o estado global independente do AstroLSP.

O que verificava: correção da colisão descoberta entre `vim.g.autoformat` e o
estado próprio `vim.g.conform_autoformat`.

## 11. Diagnóstico do erro transitório `E212: "-stdin-"`

Durante a criação do primeiro harness, comandos Lua eram executados antes de
`VimEnter`. O Lazy reexecutava `BufWritePre` nesse contexto e o teste produzia
um falso erro de gravação. Os seguintes comandos ajudaram a isolar a causa.

### Conferir o buffer antes e depois de `:edit`

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  print('before='..vim.api.nvim_buf_get_name(0)); \
  vim.cmd('edit! /tmp/codex-nvim-feature-tests/lua_project/format.lua'); \
  print('after='..vim.api.nvim_buf_get_name(0)); \
  print('bt='..vim.bo.buftype..' mod='..tostring(vim.bo.modified))" \
  "+qa!"
```

### Listar autocmds de escrita

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local c=require('conform'); \
  vim.cmd('edit! /tmp/codex-nvim-feature-tests/lua_project/format.lua'); \
  print(vim.inspect(vim.api.nvim_get_autocmds({event='BufWritePre'})))" \
  "+qa!"
```

### Testar escrita sem autocmds

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local c=require('conform'); \
  vim.cmd('edit! /tmp/codex-nvim-feature-tests/lua_project/format.lua'); \
  vim.cmd('noautocmd write'); \
  print('ok')" \
  "+qa!"
```

### Isolar grupos de autocmd

O mesmo teste foi repetido removendo temporariamente, em processos separados:

```lua
vim.api.nvim_del_augroup_by_name("create_dir")
vim.api.nvim_del_augroup_by_name("astrolsp_createfiles_events")
vim.api.nvim_del_augroup_by_name("lazy_handler_event")
```

Finalidade: localizar qual camada reproduzia a escrita aninhada.

Resultado: a execução antes de `VimEnter` era artificial. Os testes definitivos
foram movidos para o fluxo normal de abertura, espera e salvamento.

## 12. Testes funcionais do `nvim-lint`

### Selene

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/lint.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua vim.api.nvim_exec_autocmds('InsertLeave',{buffer=0}); \
  assert(vim.wait(15000,function() return #vim.diagnostic.get(0)>0 end,50)); \
  local d=vim.diagnostic.get(0); \
  print('SELENE_DIAGNOSTICS='..#d); \
  assert(vim.tbl_contains(vim.tbl_map(function(x) return x.source end,d),'selene'))" \
  "+qa!"
```

Finalidade: confirmar que Selene era iniciado com a raiz de `selene.toml`.

Resultado: um diagnóstico `unused_variable`.

### SQLFluff

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/sql_project/lint.sql \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua vim.api.nvim_exec_autocmds('InsertLeave',{buffer=0}); \
  assert(vim.wait(15000,function() return #vim.diagnostic.get(0)>0 end,50)); \
  local d=vim.diagnostic.get(0); \
  print('SQLFLUFF_DIAGNOSTICS='..#d); \
  assert(vim.tbl_contains(vim.tbl_map(function(x) return x.source end,d),'sqlfluff'))" \
  "+qa!"
```

Finalidade: validar diagnóstico SQL com `.sqlfluff`.

Resultado: seis violações de layout esperadas.

### ShellCheck

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/shell_project/lint.sh \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua vim.api.nvim_exec_autocmds('InsertLeave',{buffer=0}); \
  assert(vim.wait(15000,function() return #vim.diagnostic.get(0)>0 end,50)); \
  local d=vim.diagnostic.get(0); \
  print('SHELLCHECK_DIAGNOSTICS='..#d); \
  assert(vim.tbl_contains(vim.tbl_map(function(x) return x.source end,d),'shellcheck'))" \
  "+qa!"
```

Finalidade: manter o diagnóstico shell após a remoção de `none-ls`.

Resultado: diagnóstico `SC2086`.

### Não executar Selene sem configuração

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/no_config.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 1000m" \
  "+lua vim.api.nvim_exec_autocmds('InsertLeave',{buffer=0}); \
  vim.wait(1000); \
  local d=vim.diagnostic.get(0); \
  print('UNCONFIGURED_SELENE_DIAGNOSTICS='..#d); \
  assert(#d==0)" \
  "+qa!"
```

Finalidade: confirmar que projetos sem `selene.toml` não recebiam diagnósticos
indevidos.

### Validar lint somente após salvamento

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/lint.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua vim.diagnostic.reset(nil,0); \
  vim.cmd('write'); \
  assert(vim.wait(15000,function() return #vim.diagnostic.get(0)>0 end,50)); \
  local d=vim.diagnostic.get(0); \
  assert(vim.tbl_contains(vim.tbl_map(function(x) return x.source end,d),'selene')); \
  print('LINT_ON_SAVE=PASS diagnostics='..#d)" \
  "+qa!"
```

Finalidade: testar a otimização que removeu `InsertLeave` do autocmd final.

O que verificava: execução na abertura e após `BufWritePost`, evitando iniciar
o processo Python do SQLFluff a cada saída do modo de inserção.

## 13. Testes do Snacks Explorer e TODOs

### Abrir e fechar o Explorer pelo atalho

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/todo_project/notes.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local cb=vim.fn.maparg('<Space>e','n',false,true).callback; \
  cb(); \
  assert(vim.wait(5000,function() \
    local p=require('snacks').picker.get({source='explorer'})[1]; \
    return p and p:is_focused() \
  end,50)); \
  local p=require('snacks').picker.get({source='explorer'})[1]; \
  cb(); \
  assert(vim.wait(3000,function() return p.closed end,50)); \
  print('EXPLORER_TOGGLE_MAPPING=PASS')" \
  "+qa!"
```

Finalidade: confirmar que `<Leader>e` abria e fechava a mesma instância.

### Alternar o foco

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/todo_project/notes.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local open=vim.fn.maparg('<Space>e','n',false,true).callback; \
  local focus=vim.fn.maparg('<Space>o','n',false,true).callback; \
  open(); \
  assert(vim.wait(5000,function() \
    local p=require('snacks').picker.get({source='explorer'})[1]; \
    return p and p:is_focused() \
  end,50)); \
  local p=require('snacks').picker.get({source='explorer'})[1]; \
  focus(); \
  assert(not p:is_focused()); \
  focus(); \
  assert(vim.wait(3000,function() return p:is_focused() end,50)); \
  p:close(); \
  print('EXPLORER_FOCUS_MAPPING=PASS')" \
  "+qa!"
```

Finalidade: validar o comportamento preservado de `<Leader>o`.

### Testar destaque real de TODOs

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/todo_project/notes.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local m=require('mini.hipatterns').get_matches(0); \
  print('HIPATTERNS_MATCHES='..#m); \
  print(vim.inspect(m)); \
  assert(#m>=2)" \
  "+qa!"
```

Finalidade: confirmar que `TODO` e `FIXME` receberam extmarks reais.

### Testar Explorer, pesquisa e atalhos de TODO em conjunto

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/todo_project/notes.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local s=require('snacks'); \
  local e=s.explorer({cwd=vim.fn.getcwd()}); \
  assert(e); \
  assert(vim.wait(5000,function() return e:is_focused() end,50)); \
  e:close(); \
  assert(vim.wait(3000,function() return e.closed end,50)); \
  assert(vim.tbl_count(require('mini.hipatterns').config.highlighters)==18); \
  local p=s.picker.grep({ \
    cwd='/tmp/codex-nvim-feature-tests/todo_project', \
    search=[=[\\b(TODO|FIXME)\\b]=], \
    live=false \
  }); \
  assert(p); \
  assert(vim.wait(10000,function() return #p.list.items>=2 end,50)); \
  p:close(); \
  print('EXPLORER_TODO=PASS items='..#p.list.items)" \
  "+qa!"
```

Finalidade: testar abertura, foco, fechamento, 18 highlighters e resultados da
busca regex.

## 14. Testes dos atalhos do AstroLSP e Conform

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-feature-tests/lua_project/lint.lua \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 1000m" \
  "+lua local a=require('astrolsp'); \
  print('N_LF='..vim.inspect(a.config.mappings.n['<Space>lf'])); \
  print('V_LF='..vim.inspect(a.config.mappings.v['<Space>lf'])); \
  assert(a.config.mappings.n['<Space>lf']==false); \
  assert(a.config.mappings.v['<Space>lf']==false); \
  assert(vim.fn.maparg('<Space>lf','n',false,true).buffer==0); \
  print('LSP_FORMAT_MAPPING=PASS')" \
  "+qa!"
```

Finalidade: garantir que um LSP anexado não recriava mappings buffer-local de
formatação.

O que verificava: Conform permanecia responsável por `<Leader>lf`,
`<Leader>uf` e `<Leader>uF`.

## 15. Testes dos sete servidores LSP

O mesmo comando foi executado em paralelo, alterando somente o cliente
esperado e o arquivo:

```sh
nvim --headless -i NONE "<arquivo>" \
  "+sleep 500m" \
  "+lua require('astrocore').config.sessions.autosave=false; \
  local expected='<cliente>'; \
  assert(vim.wait(20000,function() \
    for _,c in ipairs(vim.lsp.get_clients({bufnr=0})) do \
      if c.name==expected then return true end \
    end \
  end,50)); \
  local names=vim.tbl_map(function(c) return c.name end, \
    vim.lsp.get_clients({bufnr=0})); \
  print('LSP_<cliente>=PASS '..table.concat(names,','))" \
  "+qa!"
```

| Cliente | Arquivo de teste |
| --- | --- |
| `lua_ls` | `/tmp/codex-nvim-lsp-tests/lua/init.lua` |
| `jsonls` | `/tmp/codex-nvim-lsp-tests/json/package.json` |
| `yamlls` | `/tmp/codex-nvim-lsp-tests/yaml/workflow.yaml` |
| `taplo` | `/tmp/codex-nvim-lsp-tests/toml/config.toml` |
| `sqls` | `/tmp/codex-nvim-lsp-tests/sql/query.sql` |
| `marksman` | `/tmp/codex-nvim-lsp-tests/markdown/README.md` |
| `rust_analyzer` | `/tmp/codex-nvim-lsp-tests/rust/src/main.rs` |

Finalidade: confirmar que todos os servidores configurados anexavam ao
filetype correto.

Resultado: os sete clientes foram anexados com sucesso.

## 16. SchemaStore

```sh
nvim --headless -i NONE \
  /tmp/codex-nvim-lsp-tests/json/package.json \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local j=#require('schemastore').json.schemas(); \
  local y=vim.tbl_count(require('schemastore').yaml.schemas()); \
  print(('SCHEMAS json=%d yaml=%d'):format(j,y)); \
  assert(j>1000 and y>1000)" \
  "+qa!"
```

Finalidade: materializar os catálogos usados por `jsonls` e `yamlls`.

Resultado observado: 1.402 schemas JSON e 1.309 schemas YAML.

## 17. Health checks

### Primeira execução

```sh
nvim --headless -i NONE \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+checkhealth astrocore astronvim astrolsp lazy vim.deprecated provider nvim-treesitter mason conform snacks" \
  "+sleep 2s" \
  "+lua print(table.concat(vim.api.nvim_buf_get_lines(0,0,-1,false),'\\n'))" \
  "+qa!"
```

Finalidade: executar os health checks centrais.

O que revelou: alguns módulos ainda não haviam carregado porque comandos `+`
rodam antes de `VimEnter`, produzindo falsos “No healthcheck found”.

### Execução definitiva após `VimEnter`

Foi criado em `/tmp` um script que carregava explicitamente os plugins e
executava:

```vim
:checkhealth astrocore astrolsp astronvim conform lazy mason nvim-treesitter snacks vim.deprecated vim.provider
```

O processo foi iniciado com:

```sh
nvim --headless -i NONE \
  --cmd "autocmd VimEnter * ++once lua dofile('/tmp/codex-nvim-feature-tests/health.lua')"
```

Finalidade: executar o health somente depois do ciclo completo de
inicialização.

Resultados relevantes:

- AstroCore, AstroLSP, AstroNvim, Lazy, Treesitter, APIs depreciadas e
  providers aprovados;
- aviso esperado do Conform fora de uma raiz com `.sqlfluff`;
- avisos opcionais do Mason para Composer e Julia;
- avisos do health global do Snacks para módulos desabilitados e ambiente
  headless sem UI gráfica.

## 18. Medição de startup

```sh
nvim --headless -i NONE \
  --startuptime /dev/stdout \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+qa!" | tail -5
```

Finalidade: medir o startup sem criar um relatório permanente.

Resultados observados:

- aproximadamente 32,6 ms após as substituições;
- aproximadamente 32,4 ms após restaurar `transparent.nvim`.

O que verificava: se as mudanças introduziam regressão perceptível de
inicialização.

## 19. Inspeção e testes de `transparent.nvim`

### Conferir instalação e comandos oficiais

```sh
find /home/albano/.local/share/nvim/lazy/transparent.nvim \
  -maxdepth 3 -type f -printf '%P\n' | sort
```

```sh
rg -n 'Transparent|toggle|clear\\(' \
  /home/albano/.local/share/nvim/lazy/transparent.nvim \
  -g '*.lua' -g '*.vim'
```

```sh
git -C /home/albano/.local/share/nvim/lazy/transparent.nvim \
  log -1 --format='%H %ad %s' --date=iso-strict
```

Finalidade: inspecionar o código realmente instalado.

O que verificava: comandos `TransparentEnable`, `TransparentDisable` e
`TransparentToggle`, autocmds de `ColorScheme` e revisão instalada.

### Verificar o cache

```sh
if test -f /home/albano/.local/share/nvim/transparent_cache; then
  printf 'cache='
  sed -n '1p' /home/albano/.local/share/nvim/transparent_cache
else
  echo 'cache=absent'
fi
```

Finalidade: confirmar o estado persistido da transparência.

Resultado final: `true`.

### Alternar fundo transparente e sólido

```sh
nvim --headless -i NONE README.md \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local function bg(name) \
    return vim.api.nvim_get_hl(0,{name=name,link=false}).bg \
  end; \
  assert(vim.fn.exists(':TransparentEnable')==2); \
  assert(vim.fn.exists(':TransparentDisable')==2); \
  assert(vim.fn.exists(':TransparentToggle')==2); \
  vim.cmd('TransparentDisable'); \
  local solid=bg('Normal'); \
  assert(vim.g.transparent_enabled==false and solid~=nil); \
  vim.cmd('TransparentEnable'); \
  vim.wait(100); \
  assert(vim.g.transparent_enabled==true); \
  assert(bg('Normal')==nil and bg('NormalFloat')==nil); \
  print('TRANSPARENCY_TOGGLE=PASS')" \
  "+qa!"
```

Finalidade: testar o efeito visual através dos grupos de highlight.

O que verificava:

- fundo sólido restaurado por `TransparentDisable`;
- `Normal` e `NormalFloat` sem background após `TransparentEnable`;
- estado final habilitado.

### Validar temporariamente os aliases restaurados

Antes da solicitação final para removê-los, os aliases antigos também foram
testados:

```sh
nvim --headless -i NONE README.md \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local function bg(name) \
    return vim.api.nvim_get_hl(0,{name=name,link=false}).bg \
  end; \
  assert(vim.fn.exists(':TransparentWindowEnable')==2); \
  assert(vim.fn.exists(':TransparentWindowDisable')==2); \
  vim.cmd('TransparentWindowDisable'); \
  assert(vim.g.transparent_enabled==false and bg('Normal')~=nil); \
  vim.cmd('TransparentWindowEnable'); \
  assert(vim.g.transparent_enabled==true and bg('Normal')==nil); \
  print('TRANSPARENCY_TOGGLE=PASS')" \
  "+qa!"
```

Finalidade: confirmar que os nomes antigos funcionavam antes de serem
explicitamente removidos.

### Verificar transparência do Snacks

```sh
nvim --headless -i NONE README.md \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua local names=vim.fn.getcompletion('SnacksPicker','highlight'); \
  local opaque={}; \
  for _,name in ipairs(names) do \
    local hl=vim.api.nvim_get_hl(0,{name=name,link=false}); \
    if hl.bg~=nil then opaque[#opaque+1]=name end \
  end; \
  print(('SNACKS_PICKER_GROUPS=%d opaque=%d'):format(#names,#opaque)); \
  assert(#names>0 and #opaque==0); \
  print('TRANSPARENT_SNACKS=PASS')" \
  "+qa!"
```

Finalidade: confirmar que Explorer e Picker não mantinham backgrounds opacos.

Resultado: sete grupos `SnacksPicker*`, todos transparentes.

### Confirmar remoção dos aliases

```sh
nvim --headless -i NONE README.md \
  "+lua require('astrocore').config.sessions.autosave=false" \
  "+sleep 500m" \
  "+lua assert(vim.fn.exists(':TransparentEnable')==2); \
  assert(vim.fn.exists(':TransparentDisable')==2); \
  assert(vim.fn.exists(':TransparentToggle')==2); \
  assert(vim.fn.exists(':TransparentWindowEnable')==0); \
  assert(vim.fn.exists(':TransparentWindowDisable')==0); \
  vim.cmd('TransparentDisable'); \
  assert(vim.g.transparent_enabled==false); \
  vim.cmd('TransparentEnable'); \
  assert(vim.g.transparent_enabled==true); \
  print('TRANSPARENT_NATIVE_COMMANDS_ONLY=PASS')" \
  "+qa!"
```

Finalidade: atender à solicitação final de manter somente os comandos oficiais.

Resultado: três comandos nativos presentes e os dois aliases ausentes.

## 20. Verificação física dos diretórios de plugins

```sh
for plugin in \
  plenary.nvim \
  none-ls.nvim \
  mason-null-ls.nvim \
  neo-tree.nvim \
  nvim-window-picker \
  todo-comments.nvim
do
  if test -e "/home/albano/.local/share/nvim/lazy/$plugin"; then
    printf '%s=PRESENT\n' "$plugin"
  else
    printf '%s=absent\n' "$plugin"
  fi
done
```

Finalidade: verificar o estado no disco, independentemente do grafo do Lazy.

O que verificava: remoção física de todos os plugins antigos.

Também foi usado:

```sh
test ! -d /home/albano/.local/share/nvim/lazy/plenary.nvim &&
test ! -d /home/albano/.local/share/nvim/lazy/nvim-window-picker &&
echo 'FINAL_VALIDATION=PASS'
```

Finalidade: falhar imediatamente caso um dos principais órfãos reaparecesse.

## 21. Operações que não eram comandos de terminal

### Edições

Todos os arquivos do repositório e fixtures de teste foram criados ou alterados
com a ferramenta de patch. Entre eles:

- `docs/migration_v5_to_v6.md`;
- `docs/updates_plenary_features.md`;
- `docs/commands_session_migration-nvim_30_07_2026.md`;
- `lua/plugins/conform.lua`;
- `lua/plugins/nvim-lint.lua`;
- `lua/plugins/snacks.lua`;
- `lua/plugins/todo.lua`;
- `lua/plugins/transparent.lua`;
- `lua/plugins/astrolsp.lua`;
- `lua/plugins/disabled.lua`;
- `lua/plugins/tokyonight.lua`;
- `README.md`;
- `lazy-lock.json`.

`lua/plugins/none-ls.lua` e `lua/plugins/neo-tree.lua` foram removidos pela
mesma ferramenta.

### Consultas à documentação oficial

Foram consultadas, por ferramenta web, as documentações oficiais de:

- AstroNvim v6;
- Conform;
- `nvim-lint`;
- Snacks Explorer e Picker;
- `mini.hipatterns`;
- Plenary;
- TokyoNight;
- `xiyaowong/transparent.nvim`.

Essas consultas validaram APIs, opções atuais, comandos suportados e o aviso
de encerramento da manutenção ativa do Plenary. Elas não executaram comandos
no sistema nem modificaram o repositório.

### Tentativas sem efeito

Uma tentativa de combinar a verificação do grafo com um padrão `rg` contendo
aspas simples e duplas terminou no Bash com:

```text
unexpected EOF while looking for matching `"'
```

Nenhuma inspeção foi executada por essa tentativa. O comando foi corrigido e a
versão funcional está registrada na seção de confirmação do Plenary.

## 22. Resultado final verificado

- AstroNvim 6.0.6 sobre Neovim 0.12.4.
- 44 plugins ativos.
- AstroCommunity, `nvim-cmp` e Plenary ausentes.
- Conform responsável pela formatação.
- `nvim-lint` responsável por Selene, SQLFluff e ShellCheck.
- Snacks Explorer substituindo Neo-tree.
- `mini.hipatterns` e Snacks substituindo Todo Comments.
- `transparent.nvim` instalado diretamente.
- Somente `TransparentEnable`, `TransparentDisable` e `TransparentToggle`
  disponíveis.
- Sete LSPs anexados com sucesso.
- StyLua, Selene, `luac`, JSON, health checks centrais e smoke tests aprovados.
- Startup headless próximo de 32 ms.
