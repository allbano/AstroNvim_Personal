# Configuração pessoal do Neovim

Configuração baseada no AstroNvim v7 e compatível com Neovim 0.12 ou posterior. Todas as
extensões adicionais são declaradas diretamente neste repositório; o
AstroCommunity não é utilizado.

## Recursos

- Completion com `blink.cmp` e snippets do AstroNvim.
- LSP para Lua, Rust, JSON, YAML, SQL, TOML e Markdown.
- Schemas atuais para JSON e YAML com `schemastore.nvim`.
- Formatação com `conform.nvim`, StyLua e SQLFluff, usando LSP como fallback.
- Diagnóstico externo com `nvim-lint`, Selene, SQLFluff e ShellCheck.
- Interface com TokyoNight e Catppuccin, com a última escolha de tema persistida
  entre sessões e alternável por `:colorscheme` ou `<Leader>ft`, transparência
  alternável por `transparent.nvim`, Noice, Snacks Explorer e Terminal, Aerial,
  Rainbow Delimiters e destaque de TODOs com `mini.hipatterns`.
- Terminal interno (`:terminal`/`Snacks.terminal`) transparente sobre o fundo do
  emulador, preservando as cores ANSI do bash.
- Winbar com caminho, nome do arquivo e breadcrumbs de símbolos.

## Requisitos

- Neovim 0.12 ou posterior.
- Git, `curl` e um compilador C para instalação de plugins e parsers.
- Uma Nerd Font para os ícones.
- Toolchain Rust com `cargo` e `rustc`; Mason instala o Rust Analyzer.

Os demais servidores, formatadores e linters são instalados automaticamente
pelo Mason na primeira inicialização.

## Instalação

Faça backup da configuração e dos dados existentes antes de clonar:

```sh
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
git clone <url-do-repositorio> ~/.config/nvim
nvim
```

O `lazy-lock.json` faz parte do repositório para que máquinas diferentes
resolvam exatamente as mesmas revisões dos plugins.

## Transparência

Use `:TransparentEnable`, `:TransparentDisable` ou `:TransparentToggle`.

## Manutenção

Use `:Lazy update` para atualizar plugins e `:MasonToolsUpdate` para atualizar
ferramentas externas. Depois de uma atualização, execute estas verificações
dentro do Neovim, onde os binários isolados pelo Mason estão no `PATH`:

```vim
:checkhealth
:!stylua --check .
:!selene .
:Lazy check
```

O roteiro e as decisões da migração v5 → v6 estão em
[`docs/migration_v5_to_v6.md`](docs/migration_v5_to_v6.md).
A implantação que removeu a dependência transitiva de `plenary.nvim` está em
[`docs/updates_plenary_features.md`](docs/updates_plenary_features.md).

## Estrutura

- `init.lua`: bootstrap mínimo do `lazy.nvim`.
- `lua/lazy_setup.lua`: import do AstroNvim v7 e dos specs locais.
- `lua/plugins/`: plugins e overrides separados por responsabilidade.
- `lua/config/`: módulos auxiliares (persistência de tema e transparência do
  terminal).
- `docs/`: documentação de manutenção e migração.
