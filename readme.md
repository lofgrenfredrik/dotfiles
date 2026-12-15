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

Link each skill into the personal skills directory:

```sh
mkdir -p ~/.agents/skills
for skill in bug-investigation pair-programming pane wt-clean wt-prr wt-switch; do
  ln -s "$HOME/Repos/lofgrenfredrik/dotfiles/skills/$skill" "$HOME/.agents/skills/$skill"
done
```

If a destination already exists, inspect it before replacing it.
