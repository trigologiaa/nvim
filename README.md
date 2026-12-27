# Neovim Configuration

Personal Neovim configuration for Arch Linux and Hyprland, built from scratch in Lua without a distribution.

Plugins are managed with lazy.nvim, language servers and command line tools with Mason, formatting with conform.nvim, linting with nvim-lint, and syntax parsers with nvim-treesitter.

The configuration is written from scratch instead of extending a distribution such as LazyVim. It is mainly used for teaching-assistant work and for writing Go, Lua, Python, Java, C, Ruby, R, SQL, VHDL, Kotlin, JavaScript/TypeScript, HTML, Vue and Markdown.

Tested with Neovim 0.13.0. Neovim 0.12 or newer is required because nvim-treesitter tracks its main branch.

![Neovim editing a Go file with LSP diagnostics and lualine statusline](./assets/neovim-editor.png)

## Table of Contents

- [Screenshots](#screenshots)
- [Requirements](#requirements)
- [Installation](#installation)
- [Layout](#layout)
- [Languages and tools](#languages-and-tools)
- [Tests and debugging](#tests-and-debugging)
- [Keymaps](#keymaps)
  - [Files, buffers and search](#files-buffers-and-search)
  - [Code, LSP and diagnostics](#code-lsp-and-diagnostics)
  - [Debug](#debug)
  - [Tests](#tests)
  - [Git and GitHub](#git-and-github)
  - [Projects, database and utilities](#projects-database-and-utilities)
  - [UI and appearance](#ui-and-appearance)
- [Editor behavior](#editor-behavior)
- [Plugins](#plugins)
- [Commands and maintenance](#commands-and-maintenance)

## Screenshots

|                                                                                                                                                                |                                                                                                                              |
| :------------------------------------------------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------: |
| [![Neovim dashboard with quick actions, version, Mason package count, and lazy.nvim statistics](./assets/neovim-dashboard.png)](./assets/neovim-dashboard.png) |  [![Neotest test tree with passing Go tests next to a Go test file](./assets/neovim-tests.png)](./assets/neovim-tests.png)   |
|                [![Go debugging session with DAP scopes, watches, and embedded terminal](./assets/neovim-debug.png)](./assets/neovim-debug.png)                 | [![Telescope live grep results and file preview in a Rails project](./assets/neovim-finder.png)](./assets/neovim-finder.png) |

## Requirements

Programs that are not installed by Mason:

- Neovim 0.12+ (tested with 0.13.0)
- git, make, gcc, curl, tar, unzip
- ripgrep
- fzf
- kitty
- yazi
- lazygit
- GitHub CLI (`gh`); `glab` is optional for GitLab gists
- wl-clipboard (`wl-copy` and `wl-paste`)
- Go, Python 3, Java 21, Node.js/npm, Ruby, R, and Lua
- `luarocks` and `busted` if Lua tests are needed
- `ts-node` if debugging TypeScript files with the Node adapter

Java support starts jdtls through nvim-jdtls and expects Lombok at `~/.java/lombok.jar`. The Kotlin language server uses `KOTLIN_JAVA_HOME` when set, otherwise `/usr/lib/jvm/java-21-openjdk/`.

Mason installs the language servers, formatters, linters and debug adapters listed in `lua/plugins/lsp/mason-lspconfig.lua` and `lua/plugins/lsp/mason-tool-installer.lua`. The C and Lua debug configurations also expect `codelldb` and `local-lua-debugger-vscode` to be available through Mason or on `PATH`.

## Installation

Back up any existing configuration first, then clone this repository into the Neovim config directory:

```sh
git clone <repository-url> ~/.config/nvim
```

Start Neovim. lazy.nvim will install the plugins on the first run. Then restore the lockfile if necessary and install the Mason tools:

```vim
:Lazy restore
:Mason
```

Parsers listed in `lua/plugins/syntax/nvim-treesitter.lua` are installed by nvim-treesitter after the UI starts. Run `:TSUpdate` after updating Neovim or the plugin.

## Layout

| Path                        | Purpose                                                                                          |
| --------------------------- | ------------------------------------------------------------------------------------------------ |
| `init.lua`                  | Loads the option, plugin manager, command, LSP, diagnostic, function, autocmd and keymap modules |
| `lua/config/options.lua`    | Editor options and environment setup                                                             |
| `lua/config/keymap.lua`     | Leader keymaps                                                                                   |
| `lua/config/autocmd.lua`    | Autocommands, filetype behaviour and the `:Format` command                                       |
| `lua/config/lsp.lua`        | LSP server overrides and filetype additions                                                      |
| `lua/config/diagnostic.lua` | Diagnostic display settings                                                                      |
| `lua/config/functions.lua`  | UI toggles, file execution, linting, doc comments and project helpers                            |
| `lua/config/db.lua`         | `:DBConnect` command                                                                             |
| `lua/config/test/`          | Neotest adapter configurations                                                                   |
| `lua/jdtls/jdtls_setup.lua` | jdtls startup for Java files                                                                     |
| `lua/plugins/`              | Plugin specifications grouped by area                                                            |
| `queries/`                  | Treesitter query overrides                                                                       |
| `ftplugin/`                 | Go, Markdown, SQL and VHDL filetype settings                                                     |
| `lazy-lock.json`            | Plugin revisions                                                                                 |

## Languages and tools

| Language or filetype  | LSP                      | Formatting                                   | Linting and notes                                                                                                                                        |
| --------------------- | ------------------------ | -------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Go                    | gopls                    | gofumpt, golines                             | golangci-lint; Go buffers use tabs and a 4-space indent width; tests use neotest-golang and DAP uses delve                                               |
| Lua                   | lua_ls, lazydev          | stylua                                       | selene through `<leader>xl`; tests use neotest-busted; DAP uses local-lua or nlua                                                                        |
| Python                | pyright, ruff            | ruff organize imports, ruff fix, ruff format | ruff check through `<leader>xl`; pytest prefers `.venv/bin/python` and falls back to `python3`; DAP uses debugpy                                         |
| Java                  | jdtls through nvim-jdtls | google-java-format                           | checkstyle; tests use neotest-java; the Lombok jar is loaded from `~/.java/lombok.jar`                                                                   |
| C                     | clangd                   | clang-format                                 | cpplint through `<leader>xl`; DAP uses codelldb                                                                                                          |
| JavaScript/TypeScript | vtsls, eslint            | prettier                                     | tests use neotest-jest and neotest-vitest; DAP uses the pwa-node adapter and js-debug-adapter                                                            |
| Vue                   | vue_ls, vtsls            | prettier                                     | eslint                                                                                                                                                   |
| HTML/ERB              | html, herb_ls            | prettier, erb-format                         | erb-format is configured as `erb_format` in conform                                                                                                      |
| Ruby                  | ruby_lsp                 | none configured                              | tests use neotest-rspec and neotest-ruby-minitest; DAP uses dap-ruby                                                                                     |
| R                     | r_language_server        | air                                          | lintr through `<leader>xl`                                                                                                                               |
| SQL                   | sqls                     | sqruff                                       | Dadbod and SQL completion; SQL buffers use 4-space indentation and an 80-column color column                                                             |
| VHDL                  | vhdl_ls                  | vsg                                          | nvim-lint and `<leader>xl` both use vsg; optional `vhdl_ls.toml` in the project root; VHDL buffers use 2-space indentation and a 100-column color column |
| Kotlin                | kotlin_language_server   | none configured                              | Java 21 path is configurable with `KOTLIN_JAVA_HOME`                                                                                                     |
| Markdown              | marksman                 | prettier, markdownlint-cli2                  | render-markdown and follow-md-links; Markdown, gitcommit and text buffers enable wrapping and spell checking                                             |
| Hyprland              | hyprls                   | none configured                              | ignores `hyprlock.conf` and `hypridle.conf`                                                                                                              |

Formatting runs on save with `lsp_format = "fallback"` and can be disabled with `<leader>uf`. `:Format` formats the current buffer or a visual range through conform.nvim.

LSP servers are installed and enabled explicitly. `jdtls` is excluded from mason-lspconfig's automatic list because it is started by the `FileType java` autocmd in `lua/config/autocmd.lua`. LuaLS is configured with `vim` as a global to avoid undefined-global diagnostics in configuration files. `.mdx` and `.gotmpl` extensions are registered so marksman and gopls can attach to them. Diagnostics are shown with underlines and signs; virtual text is disabled. Inline diagnostics can be toggled with `<leader>ld`.

## Tests and debugging

Neotest adapters are configured in `lua/config/test/` for Go, Python, Java, Jest, Vitest, Busted, RSpec and Ruby Minitest. Neotest opens through the test keymaps.

DAP configurations are registered for Go, Python, Java, C, Lua, Node/TypeScript and Ruby. The debug UI opens automatically when a session starts and closes when the session ends. Breakpoints and stepping use the `<leader>d...` mappings below.

## Keymaps

The leader key is Space. Space also acts as local leader. The Which Key menu is available with `<leader>A`.

### Files, buffers and search

| Key          | Action                                     |
| ------------ | ------------------------------------------ |
| `<leader>e`  | Open Yazi                                  |
| `<leader>ff` | Telescope find files                       |
| `<leader>fn` | Create a new file in the current directory |
| `<leader>ft` | Telescope                                  |
| `<leader>fz` | FzfLua                                     |
| `<leader>st` | Telescope live grep                        |
| `<leader>sp` | Store search                               |
| `<leader>bb` | Switch to the previous buffer              |
| `<leader>bd` | Delete the current buffer                  |
| `<leader>bo` | Delete other buffers                       |
| `<leader>bs` | Telescope buffers                          |
| `<leader>ww` | Next window                                |
| `<leader>qf` | Quit without saving                        |
| `<leader>qs` | Confirm quit                               |

### Code, LSP and diagnostics

| Key          | Action                                                                     |
| ------------ | -------------------------------------------------------------------------- |
| `<leader>aa` | Code actions through tiny-code-action                                      |
| `<leader>cc` | Generate a documentation comment from the Treesitter node under the cursor |
| `<leader>cd` | Show hover information                                                     |
| `<leader>ce` | Run the current Go, Lua, Python, R, C or Java file in Luxterm              |
| `<leader>cf` | Format the buffer with conform                                             |
| `<leader>cr` | Toggle LSP references and definitions in Trouble                           |
| `<leader>cs` | Toggle document symbols in Trouble                                         |
| `<leader>lc` | Run `:checkhealth vim.lsp`                                                 |
| `<leader>ld` | Toggle inline diagnostics                                                  |
| `<leader>lh` | Show LSP progress history through Telescope                                |
| `<leader>ll` | Open Lazy                                                                  |
| `<leader>lm` | Open Mason                                                                 |
| `<leader>lu` | Run MasonUpdate                                                            |
| `<leader>rr` | Rename LSP symbol                                                          |
| `<leader>xl` | Run the configured linter for the current file in Luxterm                  |
| `<leader>xd` | Toggle Trouble diagnostics                                                 |
| `<leader>xf` | Toggle the quickfix list                                                   |
| `<leader>xh` | Run `:checkhealth`                                                         |
| `<leader>xu` | Toggle the location list                                                   |

### Debug

| Key                         | Action                         |
| --------------------------- | ------------------------------ |
| `<leader>db`                | Toggle breakpoint              |
| `<leader>dc`                | Continue                       |
| `<leader>de`                | Evaluate expression            |
| `<leader>df`                | Show DAP log                   |
| `<leader>dh`                | Run to cursor                  |
| `<leader>di`                | Step into                      |
| `<leader>dj` / `<leader>dk` | Move down or up the call stack |
| `<leader>dl`                | Run last configuration         |
| `<leader>dm`                | Toggle REPL                    |
| `<leader>dn`                | New session                    |
| `<leader>do`                | Step over                      |
| `<leader>dp`                | Pause                          |
| `<leader>dr`                | Restart frame                  |
| `<leader>dt`                | Terminate                      |
| `<leader>du`                | Toggle DAP UI                  |
| `<leader>dw`                | Show debug widgets             |
| `<leader>dT`                | Go: debug test under cursor    |
| `<leader>dL`                | Go: debug last test            |

### Tests

| Key          | Action                                      |
| ------------ | ------------------------------------------- |
| `<leader>tc` | Run tests for the current working directory |
| `<leader>tl` | Run the last test                           |
| `<leader>tn` | Run the nearest test                        |
| `<leader>to` | Toggle test overview                        |
| `<leader>tp` | Toggle test output panel                    |
| `<leader>ts` | Stop tests                                  |
| `<leader>tt` | Run tests for the current file              |

### Git and GitHub

| Key          | Action                                     |
| ------------ | ------------------------------------------ |
| `<leader>gg` | Open LazyGit                               |
| `<leader>gd` | Toggle CodeDiff                            |
| `<leader>gc` | Create gist                                |
| `<leader>gf` | Create gist from current file              |
| `<leader>gl` | List gists                                 |
| `<leader>gi` | List GitHub issues                         |
| `<leader>gp` | List GitHub pull requests                  |
| `<leader>gn` | List GitHub notifications                  |
| `<leader>gr` | Open Octohub                               |
| `<leader>gw` | Run GitHub workflows through pipeline.nvim |

### Projects, database and utilities

| Key          | Action                                        |
| ------------ | --------------------------------------------- |
| `<leader>pa` | Add project                                   |
| `<leader>pd` | Delete project                                |
| `<leader>pl` | List projects                                 |
| `<leader>po` | Project options                               |
| `<leader>sc` | Connect to a database with `:DBConnect`       |
| `<leader>su` | Open Dadbod UI                                |
| `<leader>ou` | Open URL under cursor                         |
| `<leader>ip` | Paste image into a Markdown buffer            |
| `<leader>T`  | Translate word or visual selection with Babel |
| `<leader>jp` | Run `mvn archetype:generate` in Luxterm       |
| `<leader>nh` | Notification history                          |
| `<leader>nt` | Search TODO comments                          |
| `<leader>yh` | Neoclip yank history                          |

### UI and appearance

| Key          | Action                                                                |
| ------------ | --------------------------------------------------------------------- |
| `<leader>ud` | Toggle diagnostics                                                    |
| `<leader>uf` | Toggle autoformat on save                                             |
| `<leader>uh` | Toggle inlay hints                                                    |
| `<leader>ut` | Toggle transparent background                                         |
| `<leader>uu` | Toggle inlay hints, autoformat, transparency and diagnostics together |
| `<leader>uv` | Toggle CSV view                                                       |
| `<leader>uz` | Toggle Zen Mode                                                       |
| `<leader>hh` | Toggle Hardtime                                                       |
| `<leader>ia` | Toggle autopairs                                                      |

Some mappings only exist for a particular filetype or plugin. For example, `<leader>dT` and `<leader>dL` are defined by `ftplugin/go.lua`, and CSV view mappings are provided by csvview.nvim.

## Editor behavior

- Relative line numbers, cursor line, a sign column, rounded borders, split right and split below.
- Two-space indentation by default, expanded tabs, 120-column color column.
- Undo files enabled; backup and swap files disabled.
- System clipboard through `unnamedplus`.
- `autoread` and `autowrite` enabled, with `checktime` on focus and buffer changes.
- Pasting is highlighted on `TextYankPost`, and the last cursor position is restored on `BufReadPost`.
- Saving a file creates missing parent directories.
- Help, quickfix, man, checkhealth, notification and DAP float windows close with `q`.
- Terminals enter insert mode automatically.
- Opening Neovim with a directory argument changes to that directory, opens its `README.md` if present, or starts the alpha dashboard otherwise.
- Catppuccin Mocha is the colorscheme, with transparent background enabled by default. Catppuccin integrations are enabled explicitly rather than auto-detected.
- Neovim's built-in Node, Perl, Python 3 and Ruby providers are disabled; Mason binaries are added to `PATH` from `stdpath("data")/mason/bin`.

Go buffers use tabs with a width of 4 and have DAP test mappings. SQL buffers use 4 spaces and an 80-column color column. VHDL buffers use 2 spaces and a 100-column color column. Markdown buffers use 2 spaces and a 100-column color column.

## Plugins

The plugin specs under `lua/plugins/` cover these areas:

- Plugin and tool management: lazy.nvim, mason.nvim, mason-lspconfig.nvim, mason-tool-installer.nvim, store.nvim
- LSP and syntax: nvim-lspconfig, nvim-treesitter, nvim-lint, conform.nvim, trouble.nvim, fidget.nvim, tiny-inline-diagnostic.nvim, tiny-code-action.nvim, hover.nvim, lazydev.nvim, nvim-jdtls
- Completion and snippets: blink.cmp, LuaSnip, friendly-snippets, lspkind.nvim, colorful-menu.nvim, blink-cmp-conventional-commits, blink-cmp-env, blink-emoji.nvim, blink-cmp-latex, blink-cmp-sshconfig
- UI and navigation: catppuccin, lualine.nvim, noice.nvim, nvim-notify, which-key.nvim, alpha-nvim, mini.nvim, indent-blankline.nvim, rainbow-delimiters.nvim, modicator.nvim, zen-mode.nvim, nvim-web-devicons, telescope.nvim, fzf-lua, yazi.nvim
- Editing: nvim-autopairs, nvim-ts-autotag, mini-surround, hardtime.nvim, smart-splits.nvim, nvim-early-retirement, todo-comments.nvim, csvview.nvim, url-open, nvim-neoclip.lua, babel.nvim, log-highlight.nvim
- Markdown and media: render-markdown.nvim, follow-md-links.nvim, image.nvim, img-clip.nvim
- Git and GitHub: gitsigns.nvim, lazygit.nvim, codediff.nvim, gist.nvim, octohub.nvim, octo.nvim, pipeline.nvim, nvim-unception
- Database: vim-dadbod, vim-dadbod-ui, vim-dadbod-completion
- Tests and debugging: neotest with its adapters, nvim-dap, nvim-dap-ui, nvim-dap-virtual-text, nvim-dap-go, nvim-dap-python, nvim-dap-ruby
- Terminal and remote: nvim-luxterm, live-share.nvim

## Commands and maintenance

| Command or key                         | Purpose                                   |
| -------------------------------------- | ----------------------------------------- |
| `:Lazy` or `<leader>ll`                | Plugin manager                            |
| `:Mason` or `<leader>lm`               | Tool manager                              |
| `:MasonUpdate` or `<leader>lu`         | Update Mason registries                   |
| `:checkhealth` or `<leader>xh`         | Full health check                         |
| `:checkhealth vim.lsp` or `<leader>lc` | LSP health check                          |
| `:ConformInfo`                         | Formatter information                     |
| `:TSUpdate`                            | Update Treesitter parsers                 |
| `:Format`                              | Format the current buffer or visual range |
| `:DBConnect` or `<leader>sc`           | Connect a buffer to a database            |
| `<leader>fn`                           | Create a new file                         |
| `<leader>uu`                           | Toggle the main UI toggles in one step    |

The lockfile is committed as `lazy-lock.json`; use `:Lazy restore` to reproduce the recorded plugin versions. If a Mason tool is missing, install it from `:Mason` or with `:MasonInstall <name>`. For VHDL projects with multiple files, add a `vhdl_ls.toml` file at the project root. For Java projects, the jdtls workspace is stored under `stdpath("data")/jdtls/workspace/<project>`.
