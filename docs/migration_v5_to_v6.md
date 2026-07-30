# Plano de migração do AstroNvim v5 para v6

## Objetivo

Atualizar esta configuração para AstroNvim v6 e para as APIs atuais do
Neovim 0.12, preservando as personalizações úteis e removendo exemplos,
integrações duplicadas e código que não é executado.

A instalação isolada sugerida pela documentação oficial não faz parte deste
plano, conforme solicitado. A recuperação das alterações continua possível
através do histórico e do diff do Git.

## Estado inicial

- Neovim 0.12.4.
- AstroNvim 5.3.15, fixado por `version = "^5"`.
- AstroCommunity acompanhando `main`, sem versão fixada e responsável por
  recursos que não estavam declarados localmente.
- 57 plugins resolvidos e 16 carregados no startup.
- Tempo de startup headless aproximado de 128 ms.
- Quatro depreciações observadas ao abrir um arquivo Lua.
- Configurações de `rust_analyzer`, `lua_ls` e `taplo` colocadas
  incorretamente em `AstroLSPOpts.servers`.
- `rust_analyzer` não inicia em arquivos Rust.
- `blink.cmp` e `nvim-cmp` instalados simultaneamente.
- Selene e SQLFluff registrados simultaneamente em `none-ls` e `nvim-lint`.
- `lazy-lock.json` ignorado pelo Git.

## Decisões da migração

1. Usar AstroNvim v6 estável e manter o snapshot de plugins fornecido por ele.
2. Usar `blink.cmp`, o completion padrão, como único motor de completion.
3. Remover completamente o AstroCommunity e declarar localmente apenas as
   integrações realmente usadas.
4. Configurar Lua, Rust, JSON, YAML, SQL, TOML e Markdown diretamente com
   AstroCore, AstroLSP, Mason e SchemaStore.
5. Instalar `rust_analyzer` pelo Mason e configurá-lo diretamente para
   executar Clippy sem analisar dependências.
6. Usar `conform.nvim` para StyLua, SQLFluff e fallback LSP; executar Selene,
   SQLFluff e ShellCheck diretamente com `nvim-lint`, sem APIs privadas ou
   caminhos duplicados.
7. Usar Noice para hover/signature e Snacks para notificações, removendo
   `lsp_signature.nvim` e `nvim-notify`.
8. Remover Rich Presence: `presence.nvim` existia apenas no lockfile e não
   havia configuração ativa que justificasse substituí-lo.
9. Manter `transparent.nvim` diretamente, sem AstroCommunity, usando somente
   opções atuais e preservando os comandos de ativação e desativação.
10. Usar folds nativos do Neovim/AstroNvim v6 e remover `nvim-ufo`.
11. Versionar `lazy-lock.json` para instalações reproduzíveis.

## Etapas de implementação

### 1. Atualizar o bootstrap e o núcleo

- Alterar AstroNvim de `^5` para `^6`.
- Usar `vim.uv`, disponível nas versões do Neovim suportadas pela v6.
- Remover o carregamento de `polish.lua`, que estava desativado.
- Remover filetypes fictícios do template.
- Remover `cursorcolumn` global para evitar custo de renderização em arquivos
  largos.
- Configurar o provider Python para o executável atualmente resolvido no
  `PATH`.
- Desabilitar providers Node, Perl e Ruby, pois nenhum plugin desta
  configuração os utiliza.

### 2. Migrar LSP e packs de linguagem

- Remover o import e o plugin `AstroNvim/astrocommunity`.
- Declarar diretamente os parsers de Bash, JSON, Lua, Markdown, Rust, SQL,
  TOML, Vim e YAML no AstroCore.
- Instalar diretamente com Mason os servidores e ferramentas necessários.
- Mover personalizações reais de servidores para `AstroLSPOpts.config`.
- Manter `lua_ls` sem formatação para que StyLua seja a fonte única.
- Configurar JSON e YAML com os schemas fornecidos diretamente por
  `schemastore.nvim`.
- Configurar Rust Analyzer instalado pelo Mason para executar Clippy.
- Ativar inlay hints por meio do AstroLSP.
- Remover autocmds de codelens, handlers, mappings e `on_attach` copiados do
  template; a v6 fornece equivalentes com as APIs atuais.
- Remover `.neoconf.json`, já que Neoconf foi removido do AstroNvim v6.

### 3. Consolidar completion e snippets

- Remover `nvim-cmp` e suas configurações.
- Remover as duas configurações redundantes de `lspkind.nvim`.
- Preservar bordas simples através da configuração nativa do `blink.cmp`.
- Manter LuaSnip somente através da configuração padrão do AstroNvim.

### 4. Consolidar lint e formatação

- Remover o override da função privada
  `nvim-lint._resolve_linter_by_ft`.
- Remover o timer global baseado em `vim.loop`.
- Remover linters declarados mas não instalados.
- Registrar StyLua e SQLFluff diretamente no `conform.nvim`.
- Configurar `nvim-lint` para Selene, SQLFluff e ShellCheck com autocmds
  públicos e sem timers globais.
- Ativar Selene e SQLFluff apenas em projetos que tenham seus respectivos
  arquivos de configuração.
- Deixar o Conform controlar a formatação automática e usar formatadores LSP
  como fallback, mantendo `lua_ls` e `sqls` fora desse fallback.

### 5. Atualizar UI e plugins auxiliares

- Simplificar AstroUI para usar seus ícones atuais.
- Configurar TokyoNight por `opts` e deixar AstroUI aplicar o colorscheme.
- Remover opções inexistentes e referências ao antigo Neo-tree da configuração
  de `transparent.nvim`.
- Remover overrides LSP depreciados do Noice.
- Remover a dependência não utilizada de `nvim-notify`.
- Remover `lsp_signature.nvim`.
- Desabilitar imagens de documentação do Snacks, pois os requisitos de
  terminal, parsers e renderizadores não estão disponíveis.
- Configurar Rainbow Delimiters diretamente com carregamento tardio e proteção
  para buffers grandes.
- Preservar a exclusão de HTML do Rainbow Delimiters.
- Recriar diretamente a winbar com caminho, arquivo e breadcrumbs usando a API
  suportada do AstroUI.
- Remover `presence.nvim` sem substituição por não haver configuração ativa.

### 6. Remover resíduos e código inativo

- Excluir `mason.lua`, `treesitter.lua` e `polish.lua`, todos desativados.
- Substituir e excluir `none-ls.lua` depois de migrar formatação e diagnóstico.
- Excluir a configuração inativa de `nvim-ufo`.
- Excluir regras demonstrativas do `nvim-autopairs`, incluindo o par global
  de letras `a`.
- Excluir filetypes fictícios `foo`/`fooscript`.
- Excluir `community.lua` e garantir que nenhum spec dependa de
  AstroCommunity.
- Remover `nvim.log` do repositório e adicioná-lo ao `.gitignore`.
- Atualizar o README para descrever a configuração real.

### 7. Atualizar e fixar dependências

- Remover `lazy-lock.json` do `.gitignore`.
- Executar `:Lazy update` após a troca para AstroNvim v6.
- Executar a atualização novamente se o snapshot do AstroNvim exigir uma
  segunda passagem.
- Executar `:Lazy clean` para remover plugins que deixaram de fazer parte do
  grafo.
- Preservar o novo `lazy-lock.json` no repositório.

### 8. Validar

- Formatar todo o Lua com StyLua.
- Executar Selene sem erros ou avisos.
- Iniciar Neovim headless e confirmar que o spec do Lazy não possui erros.
- Executar `:checkhealth`.
- Confirmar ausência de avisos em `:checkhealth vim.deprecated` causados pela
  configuração.
- Abrir arquivos Lua, Rust e TOML em modo headless e verificar os clientes
  LSP anexados.
- Simular `InsertEnter` e confirmar que somente `blink.cmp` está presente.
- Verificar que o Git contém apenas as alterações esperadas.

## Critérios de conclusão

- AstroNvim v6 carregando sem erro fatal.
- Nenhum arquivo de configuração desativado ou apenas demonstrativo.
- Um único motor de completion.
- Um único caminho para cada linter.
- Nenhum plugin, import ou módulo do AstroCommunity no grafo.
- Rust, Lua e TOML com LSP funcional.
- Nenhuma API depreciada usada diretamente pelo repositório.
- StyLua e Selene aprovados.
- `lazy-lock.json` versionável e atualizado.
- README e este documento coerentes com o estado final.

## Resultado da execução

Migração concluída e validada em 30 de julho de 2026:

- AstroNvim 6.0.6 executado sobre Neovim 0.12.4.
- Grafo final com 44 plugins e nenhum módulo do AstroCommunity ou
  `nvim-cmp`.
- `:Lazy update`, `:Lazy clean` e `:Lazy check` concluídos sem atualização
  pendente.
- Health checks de AstroCore, AstroNvim, Lazy, APIs depreciadas, providers e
  Treesitter concluídos sem erro ou aviso.
- Nenhuma função depreciada detectada por `vim.deprecated`.
- LSPs `lua_ls`, `rust_analyzer`, `jsonls`, `yamlls`, `sqls`, `taplo` e
  `marksman` anexados aos respectivos buffers.
- SchemaStore materializado com 1.402 schemas JSON e 1.309 schemas YAML.
- Selene, SQLFluff e ShellCheck executados pelo `nvim-lint`, com diagnósticos
  funcionais confirmados.
- Conform validado com formatação automática de Lua e SQL.
- Snacks Explorer, destaque, busca e navegação de TODOs validados.
- `transparent.nvim` restaurado diretamente; fundo transparente e sólido
  validados pelos comandos nativos.
- Startup headless aquecido medido em aproximadamente 33 ms, contra
  aproximadamente 128 ms no estado inicial.

O health check completo do Snacks inspeciona também módulos explicitamente
desabilitados. Por isso, em modo headless ele ainda relata requisitos de
imagem e que dashboard/input/picker não abriram; esses avisos não representam
recursos habilitados nem erros de startup.

## Dependência transitiva resolvida

`plenary.nvim` informa que não é mais mantido ativamente e que correções
críticas seriam aceitas somente até 30 de junho de 2026. A revisão posterior
substituiu `none-ls`, Neo-tree e Todo Comments por Conform, `nvim-lint`,
Snacks Explorer e `mini.hipatterns`. `plenary.nvim` e os antigos consumidores
foram removidos do grafo, do diretório de plugins e do lockfile.

O plano detalhado, os critérios e os testes dessa implantação estão em
[`updates_plenary_features.md`](updates_plenary_features.md).

## Referências verificadas

- [Guia oficial de migração para AstroNvim v6](https://docs.astronvim.com/configuration/v6_migration/)
- [Plugins padrão do AstroNvim](https://docs.astronvim.com/reference/default_plugins/)
- [Aviso de manutenção do plenary.nvim](https://github.com/nvim-lua/plenary.nvim#important-notice)
