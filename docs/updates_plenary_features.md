# Plano de implantação das substituições de `plenary.nvim`

**Status:** concluído e validado em 30 de julho de 2026.

## Objetivo

Remover `plenary.nvim` do grafo de plugins sem perder as funções atualmente
fornecidas por `none-ls`, Neo-tree e Todo Comments. A implantação mantém o
AstroNvim v6, não usa AstroCommunity e preserva os atalhos já conhecidos.

## Estado anterior

- `none-ls` fornece formatação com StyLua e SQLFluff, além de diagnósticos com
  Selene e SQLFluff.
- `nvim-lint` executa somente ShellCheck.
- Neo-tree fornece o explorador em `<Leader>e` e o foco em `<Leader>o`.
- Todo Comments destaca palavras de acompanhamento, permite buscá-las em
  `<Leader>fT` e navegar com `]T` e `[T`.
- `none-ls`, Neo-tree e Todo Comments dependem de `plenary.nvim`.
- `plenary.nvim` encerrou a manutenção ativa e o período anunciado para
  correções críticas terminou em 30 de junho de 2026.

## Arquitetura de substituição

| Função | Implementação anterior | Implementação nova |
| --- | --- | --- |
| Formatação Lua | `none-ls` + StyLua | `conform.nvim` + StyLua |
| Formatação SQL | `none-ls` + SQLFluff | `conform.nvim` + SQLFluff |
| Diagnóstico Lua | `none-ls` + Selene | `nvim-lint` + Selene |
| Diagnóstico SQL | `none-ls` + SQLFluff | `nvim-lint` + SQLFluff |
| Diagnóstico shell | `nvim-lint` + ShellCheck | Mantido |
| Explorador | Neo-tree | Snacks Explorer |
| Destaque de TODOs | Todo Comments | `mini.hipatterns` |
| Busca de TODOs | Todo Comments + Snacks | Busca regex direta do Snacks Picker |
| Navegação de TODOs | Todo Comments | Busca nativa do Neovim |

## Ordem de implantação

### 1. Migrar formatação

1. Adicionar `conform.nvim` com carregamento em `BufWritePre`.
2. Configurar StyLua para arquivos Lua.
3. Configurar SQLFluff somente quando o projeto tiver `.sqlfluff`.
4. Usar formatação LSP como fallback para as demais linguagens.
5. Desativar o format-on-save do AstroLSP para evitar duas escritas
   concorrentes.
6. Preservar o timeout de dois segundos.

### 2. Migrar diagnósticos externos

1. Ampliar `nvim-lint` para Selene, SQLFluff e ShellCheck.
2. Executar Selene somente quando `selene.toml` estiver presente.
3. Executar SQLFluff somente quando `.sqlfluff` estiver presente.
4. Manter ShellCheck para buffers `sh`.
5. Usar apenas APIs públicas e autocmds locais ao plugin.

### 3. Migrar o explorador

1. Habilitar o módulo Explorer do Snacks.
2. Manter status Git, diagnósticos, acompanhamento do arquivo atual e
   observação de alterações.
3. Preservar `<Leader>e` para abrir/fechar o explorer.
4. Preservar `<Leader>o` para alternar o foco e revelar o arquivo atual.
5. Permitir que o Snacks substitua o netrw ao abrir diretórios.
6. Remover o override e o plugin Neo-tree.

### 4. Migrar TODOs

1. Adicionar `mini.hipatterns` na versão estável.
2. Destacar categorias de erro, aviso, informação e desempenho/teste.
3. Preservar `<Leader>fT` com uma busca regex do Snacks Picker.
4. Preservar `]T` e `[T` usando a busca nativa do Neovim.
5. Remover Todo Comments.

### 5. Remover integrações antigas

1. Desativar os specs padrão de `none-ls`, `mason-null-ls`, Neo-tree e Todo
   Comments.
2. Excluir os arquivos locais de configuração substituídos.
3. Executar `:Lazy update` para instalar os substitutos.
4. Executar `:Lazy clean` para remover plugins órfãos.
5. Confirmar que `plenary.nvim`, `nvim-window-picker`, `none-ls`,
   `mason-null-ls`, Neo-tree e Todo Comments não estão no grafo nem no
   lockfile.

### 6. Validar

1. Executar StyLua e Selene sobre o repositório.
2. Validar sintaxe de todos os arquivos Lua e integridade do lockfile.
3. Formatar um buffer Lua real por meio do Conform.
4. Confirmar os diagnósticos de Selene, SQLFluff e ShellCheck.
5. Abrir, focar e fechar o Snacks Explorer.
6. Confirmar o destaque, a busca e a navegação de TODOs.
7. Revalidar todos os LSPs e os schemas JSON/YAML.
8. Executar os health checks e verificar APIs depreciadas.
9. Medir novamente o startup.

## Critérios de conclusão

- `plenary.nvim` ausente do grafo e do `lazy-lock.json`.
- Nenhuma referência operacional a `none-ls`, `mason-null-ls`, Neo-tree ou
  Todo Comments.
- Formatação automática preservada sem execução duplicada.
- Selene, SQLFluff e ShellCheck produzindo diagnósticos.
- Snacks Explorer funcional nos atalhos anteriores.
- Destaque, busca e navegação de TODOs preservados.
- AstroCommunity e `nvim-cmp` continuam ausentes.
- Health checks centrais, StyLua, Selene e smoke test aprovados.

## Reversão

As mudanças permanecem no worktree do Git. Se algum comportamento precisar
ser restaurado, o diff permite recuperar separadamente os arquivos de
formatação, lint, explorer ou TODOs antes de criar um commit.

## Resultado da implantação

### Alterações realizadas

- Adicionado `conform.nvim` para StyLua, SQLFluff e fallback LSP.
- O Conform depende explicitamente do Mason para disponibilizar seus
  executáveis mesmo no primeiro salvamento após o dashboard.
- Os toggles de formatação usam estado próprio (`conform_autoformat`) para não
  colidir com o estado desativado do format-on-save do AstroLSP.
- `nvim-lint` passou a executar Selene, SQLFluff e ShellCheck diretamente.
- Os linters executam na abertura e depois de cada salvamento, evitando iniciar
  o processo Python do SQLFluff a cada saída do modo de inserção.
- Selene e SQLFluff só iniciam quando o projeto contém `selene.toml` e
  `.sqlfluff`, respectivamente.
- Snacks Explorer substituiu Neo-tree e preservou `<Leader>e` e `<Leader>o`.
- `mini.hipatterns`, Snacks Picker e a busca nativa substituíram Todo Comments
  em `<Leader>fT`, `]T` e `[T`.
- Os specs padrão de `none-ls`, `mason-null-ls`, Neo-tree,
  `nvim-window-picker` e Todo Comments foram desativados.
- Os diretórios órfãos foram removidos por `:Lazy clean`; suas entradas
  preservadas pelo Lazy também foram retiradas do lockfile.
- O grafo caiu de 47 para 44 plugins ativos e continua sem AstroCommunity ou
  `nvim-cmp`.
- `transparent.nvim` foi restaurado como plugin direto para manter a
  alternância de transparência, sem reintroduzir AstroCommunity ou Plenary.

### Validações executadas

| Verificação | Resultado |
| --- | --- |
| Grafo e lockfile | Substitutos presentes; seis plugins antigos ausentes |
| Formatação Lua | StyLua formatou no salvamento |
| Formatação SQL | SQLFluff formatou no salvamento com `.sqlfluff` |
| Toggles de formatação | Desativação e reativação por buffer e global aprovadas |
| Diagnóstico Lua | Selene retornou `unused_variable` |
| Diagnóstico SQL | SQLFluff retornou seis violações esperadas |
| Diagnóstico shell | ShellCheck retornou `SC2086` |
| Explorer | Abertura, foco e fechamento aprovados |
| TODOs | 18 highlighters, busca com dois resultados e navegação aprovados |
| Transparência | Fundo transparente/sólido e três comandos nativos aprovados |
| LSPs | `lua_ls`, `rust_analyzer`, `jsonls`, `yamlls`, `sqls`, `taplo` e `marksman` anexados |
| SchemaStore | 1.402 schemas JSON e 1.309 schemas YAML |
| Qualidade estática | StyLua, Selene, `luac`, JSON e `git diff --check` aprovados |
| APIs depreciadas | Nenhuma detectada por `vim.deprecated` |
| Startup headless | Aproximadamente 33 ms |

Os health checks centrais de AstroCore, AstroLSP, AstroNvim, Lazy,
Treesitter, providers e APIs depreciadas foram aprovados. O health do Conform
avisa que SQLFluff não está disponível fora de um projeto com `.sqlfluff`,
comportamento intencional e validado em um projeto configurado. O health
completo do Snacks também inspeciona recursos desabilitados e uma sessão
headless sem UI; por isso ainda lista requisitos de imagem e integrações de UI
que não fazem parte desta configuração. Mason somente avisa sobre Composer e
Julia opcionais, que não são usados pelos recursos instalados.

## Arquivos da implantação

- `lua/plugins/conform.lua`: formatação, fallback e toggles.
- `lua/plugins/nvim-lint.lua`: diagnóstico externo e descoberta de raiz.
- `lua/plugins/snacks.lua`: Explorer e atalhos compatíveis.
- `lua/plugins/todo.lua`: destaque, busca e navegação de TODOs.
- `lua/plugins/transparent.lua`: transparência e integração com Snacks.
- `lua/plugins/astrolsp.lua`: exclusão do caminho de formatação duplicado.
- `lua/plugins/disabled.lua`: bloqueio dos specs substituídos.
- `lazy-lock.json`: revisões dos substitutos sem entradas órfãs.
- `README.md`: descrição do estado operacional atual.

## Referências

- [Conform: configuração e format-on-save](https://github.com/stevearc/conform.nvim#setup)
- [nvim-lint: configuração por filetype](https://github.com/mfussenegger/nvim-lint#usage)
- [Snacks Explorer](https://github.com/folke/snacks.nvim/blob/main/docs/explorer.md)
- [Snacks Picker](https://github.com/folke/snacks.nvim/blob/main/docs/picker.md)
- [mini.hipatterns](https://github.com/nvim-mini/mini.hipatterns)
- [Aviso de manutenção do plenary.nvim](https://github.com/nvim-lua/plenary.nvim#important-notice)
