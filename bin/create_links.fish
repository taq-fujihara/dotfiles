#!/usr/bin/env fish

set SOURCE_DIR (pwd)/home
set DESTINATION_DIR $HOME
set BACKUP_ROOT (pwd)/backup
set BACKUP_DIR $BACKUP_ROOT/(date "+%Y%m%d%H%M%S")


function info
  echo (set_color brblack; echo $argv[1]; set_color normal)
end

function warn
  echo (set_color yellow; echo $argv[1]; set_color normal)
end

function error
  echo (set_color red; echo $argv[1]; set_color normal)
end

function create_link
  set -l src $SOURCE_DIR/$argv[1]
  set -l dst $DESTINATION_DIR/$argv[2]

  if test -L $dst
    info "$dst already exists (as a link). skip..."
    return
  end

  if test -e $dst
    info "$dst already exists. backup..."
    cp -r $dst $BACKUP_DIR/
    if test $status != 0
      error 'Failed to backup! Did not create link...'
      return 1
    end
  end

  mkdir -p (dirname $dst)
  ln -sfv $src $dst
end

function remove_obsolete_link
  set -l dst $DESTINATION_DIR/$argv[1]

  if test -L $dst
    warn "$dst is obsolete. removing..."
    rm $dst
  end
end


echo '==============================================================='
echo 'This script creates symbolic links of dotfiles!'
echo '==============================================================='
echo 'dotfiles source directory      :' $SOURCE_DIR
echo 'dotfiles destination directory :' $DESTINATION_DIR
echo 'backup directory               :' $BACKUP_DIR
echo '==============================================================='
echo ''
echo 'creating backup directory...'
mkdir -p $BACKUP_DIR
echo '*' > $BACKUP_ROOT/.gitignore

remove_obsolete_link .gitconfig
remove_obsolete_link .gitignore
create_link xkb .xkb
create_link agents/skills/jujutsu/SKILL.md .agents/skills/jujutsu/SKILL.md
create_link config/bat/config .config/bat/config
create_link config/containers/container.conf .config/containers/container.conf
create_link config/containers/policy.json .config/containers/policy.json
create_link config/containers/registries.conf .config/containers/registries.conf
create_link config/bottom/bottom.toml .config/bottom/bottom.toml
create_link config/docker/daemon.json .config/docker/daemon.json
create_link config/eza/theme.yml .config/eza/theme.yml
create_link config/fish/config.fish .config/fish/config.fish
create_link config/fish/fish_plugins .config/fish/fish_plugins
create_link config/fish/functions/ask-commands.fish .config/fish/functions/ask-commands.fish
create_link config/fish/functions/fileshare.fish .config/fish/functions/fileshare.fish
create_link config/fish/functions/fish_greeting.fish .config/fish/functions/fish_greeting.fish
create_link config/fish/functions/fish_title.fish .config/fish/functions/fish_title.fish
create_link config/fish/functions/fontview.fish .config/fish/functions/fontview.fish
create_link config/fish/functions/git.fish .config/fish/functions/git.fish
create_link config/fish/functions/gitroot.fish .config/fish/functions/gitroot.fish
create_link config/fish/functions/import_vscode_snippets_to_nvim.fish .config/fish/functions/import_vscode_snippets_to_nvim.fish
create_link config/fish/functions/note.fish .config/fish/functions/note.fish
create_link config/fish/functions/npmi.fish .config/fish/functions/npmi.fish
create_link config/fish/functions/printpath.fish .config/fish/functions/printpath.fish
create_link config/fish/functions/rex_scrollback_picker.fish .config/fish/functions/rex_scrollback_picker.fish
create_link config/fish/functions/scratch.fish .config/fish/functions/scratch.fish
create_link config/fish/functions/wkdir.fish .config/fish/functions/wkdir.fish
create_link config/fish/functions/wkdir_fzf.fish .config/fish/functions/wkdir_fzf.fish
create_link config/fish/functions/y.fish .config/fish/functions/y.fish
create_link config/fish/functions/zf.fish .config/fish/functions/zf.fish
create_link config/gh/config.yml .config/gh/config.yml
create_link config/git/config .config/git/config
create_link config/git/ignore .config/git/ignore
create_link config/git/hooks/force-push-confirmation.fish .config/git/hooks/force-push-confirmation.fish
create_link config/gitui/key_bindings.ron .config/gitui/key_bindings.ron
create_link config/ghostty/config.ghostty .config/ghostty/config.ghostty
create_link config/herdr/config.toml .config/herdr/config.toml
create_link config/herdr-app/keys.json .config/herdr-app/keys.json
create_link config/hunk/config.toml .config/hunk/config.toml
create_link config/jj/config.toml .config/jj/config.toml
# https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/#about-symbolic-link
create_link config/karabiner .config/karabiner
create_link config/lazygit/config.yml .config/lazygit/config.yml
create_link config/mise/config.toml .config/mise/config.toml
create_link config/mise/mise.lock .config/mise/mise.lock
create_link config/niri/config.kdl .config/niri/config.kdl
create_link config/niri/user/binds.kdl .config/niri/user/binds.kdl
create_link config/niri/user/layout.kdl .config/niri/user/layout.kdl
create_link config/nvim .config/nvim
create_link config/rex/init.lua .config/rex/init.lua
create_link config/ruff/ruff.toml .config/ruff/ruff.toml
create_link config/starship.toml .config/starship.toml
create_link config/wezterm/appearance.lua .config/wezterm/appearance.lua
create_link config/wezterm/herdr.lua .config/wezterm/herdr.lua
create_link config/wezterm/keys.lua .config/wezterm/keys.lua
create_link config/wezterm/wezterm.lua .config/wezterm/wezterm.lua
create_link config/yazi/yazi.toml .config/yazi/yazi.toml
create_link config/yazi/keymap.toml .config/yazi/keymap.toml
create_link config/yazi/theme.toml .config/yazi/theme.toml
create_link config/yazi/package.toml .config/yazi/package.toml
create_link config/zed/keymap.json .config/zed/keymap.json
create_link config/zed/settings.json .config/zed/settings.json
create_link config/zed/tasks.json .config/zed/tasks.json
create_link local/bin/annotate-md-image.fish .local/bin/annotate-md-image.fish
create_link local/bin/hjkl .local/bin/hjkl
create_link local/bin/niri-create-workspace-above-or-below.sh .local/bin/niri-create-workspace-above-or-below.sh
create_link local/bin/niri-rotate-right-columns.sh .local/bin/niri-rotate-right-columns.sh
create_link pi/agent/AGENTS.md .pi/agent/AGENTS.md
create_link pi/agent/keybindings.json .pi/agent/keybindings.json
create_link pi/agent/settings.json .pi/agent/settings.json
create_link pi/agent/extensions/agents-local.ts .pi/agent/extensions/agents-local.ts
create_link pi/agent/extensions/dangerous-command-guard.ts .pi/agent/extensions/dangerous-command-guard.ts
create_link pi/agent/extensions/skill-profiles.ts .pi/agent/extensions/skill-profiles.ts
create_link pi/agent/prompts/commit.md .pi/agent/prompts/commit.md
