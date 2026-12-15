# My dotfiles

## Brew
- https://docs.brew.sh/Installation

```sh
brew install --cask ghostty
brew install --cask appcleaner
brew install --cask raycast
brew install --cask visual-studio-code
brew install --cask font-monaspace

brew install fzf
brew install git
brew install gh
brew install jq
brew install worktrunk
brew install copilot-cli
brew install zoxide
brew install ripgrep
brew install diff-so-fancy
brew install mise
```

## Symlink config files
ln -s ~/Repos/lofgrenfredrik/dotfiles/.zshrc  ~/.zshrc

ln -s ~/Repos/lofgrenfredrik/dotfiles/.gitconfig  ~/.gitconfig

ln -s ~/Repos/lofgrenfredrik/dotfiles/.gitignore_global  ~/.gitignore_global

ln -s ~/Repos/lofgrenfredrik/dotfiles/.zsh_aliases  ~/.zsh_aliases

ln -s ~/Repos/lofgrenfredrik/dotfiles/.zsh_functions  ~/.zsh_functions

ln -s ~/Repos/lofgrenfredrik/dotfiles/.p10k.zsh  ~/.p10k.zsh

ln -s ~/Repos/lofgrenfredrik/dotfiles/config  ~/.ssh/config

## Personal agent skills

| Skill | Description |
| --- | --- |
| `/bug-investigation` | Investigates an error and proposes a fix. |
| `/pane` | Opens a Rex pane in the current directory. |
| `/wt-clean` | Opens a picker to remove worktrees and their local branches. |
| `/wt-prr` | Creates a worktree and reviews a pull request in a new Rex tab. |
| `/wt-switch` | Opens a branch in a new Rex tab, creating a worktree if needed. |
| `/unslop` | Removes AI writing patterns from text. Installed separately below. |

### Setup

Install [Rex for macOS](https://www.superlogical.com/rex/docs/installation)
and run Copilot inside a Rex terminal for `/pane`, `/wt-switch`, `/wt-prr`
and `/wt-clean`. The `/wt-clean` skill also needs the `.zsh_functions`
symlink above so interactive zsh can load the `wt-clean` function.

For `/wt-prr`, authenticate GitHub CLI with access to the PR's GitHub host
using `gh auth login`.

Link each skill into the personal skills directory:

```sh
mkdir -p ~/.agents/skills
for skill in bug-investigation pane wt-clean wt-prr wt-switch; do
  ln -s "$HOME/Repos/lofgrenfredrik/dotfiles/skills/$skill" "$HOME/.agents/skills/$skill"
done
```

If a destination already exists, inspect it before replacing it.

Install [unslop](https://github.com/cursor/plugins/blob/main/pstack/skills/unslop/SKILL.md)
into the shared skills directory:

```sh
mkdir -p ~/.agents/skills
mkdir ~/.agents/skills/unslop &&
  curl -fL https://raw.githubusercontent.com/cursor/plugins/main/pstack/skills/unslop/SKILL.md \
    -o ~/.agents/skills/unslop/SKILL.md
```

The download is a snapshot and does not update automatically. If the download
fails, remove the incomplete `unslop` directory before retrying.
