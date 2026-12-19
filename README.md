# dotfiles

This is my dotfiles repo. There are many like it, but this one is mine.

macOS + zsh + tmux + Neovim, managed with [rcm](https://github.com/thoughtbot/rcm).

## Setup

1. Install [Homebrew](https://brew.sh/).
2. Clone and link:

   ```sh
   git clone git@github.com:tombeynon/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   brew bundle            # uncomment the casks in Brewfile on a fresh machine
   rcup -v
   ```

3. In iTerm2, choose *iTerm2 → Install Shell Integration*, and set the font to a [Nerd Font](https://www.nerdfonts.com/) (Sauce Code Pro).
4. Open `nvim`. lazy.nvim installs the plugins, LSP servers and treesitter parsers on first launch.
5. Open `tmux`. TPM installs its plugins on first launch.

## Local overrides

Machine-specific or private settings go in untracked files:

- `~/.zshrc.local`: env vars, tokens, extra PATH entries
- `~/.gitconfig.local`: e.g. a work email via `includeIf`
