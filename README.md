# .dotfiles

First off, include some common aliases and functions.

```zsh
echo "source ~/.dotfiles/.myrc" >> ~/.zshrc
```

Everything else in this repo is laid out to be used with [GNU Stow](https://www.gnu.org/software/stow/). Following tools can be configured using `stow` command:

- Ghostty: `stow ghostty`
- Git: `stow git`
- Neovim: `stow nvim`
- Rex: `stow rex`
- Tmux: `stow tmux`
- WirePlumber: `stow wireplumber`

## `tmux` setup

After stowing, run the following commands for `tmux` plugin manager setup. From your home folder execute:

```zsh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Then inside `tmux`, press `<prefix> + I` to install plugins defined in `.tmux.conf` file.

Also make sure to have a proper font installed, for example if you are on mac:

```zsh
brew tap homebrew/cask-fonts
brew install --cask font-hack-nerd-font
```

You can use `FiraCode` by installing

```zsh
brew install --cask font-fira-code-nerd-font # macOS
sudo pacman -S ttf-firacode-nerd             # arch btw
```

If you use Arch by the way, you can install the fonts from [here](https://archlinux.org/groups/any/nerd-fonts/), like this:

```zsh
sudo pacman -S ttf-hack-nerd
```

### `tmux` troubleshooting

In case you have problems with config changes being applied, i.e. setting a different theme, try deleting the following folder, and then reinstalling the plugins with `<prefix> + I` 

```zsh
rm -rf ~/.tmux/plugins/tmux 
```

## `tmux` shortcuts

Some common _tmux_ shortcuts, so that I don't forget them. Current prefix is ` (backtick)

```zsh
pane zoom:                  <prefix> + z

pane resize up:             <prefix> + <M-up>
pane resize down:           <prefix> + <M-down>
pane resize left:           <prefix> + <M-left>
pane resize right:          <prefix> + <M-right>

move between panes:         <prefix> + arrows

sync panes ON:              <prefix> + e
sync panes OFF:             <prefix> + E

pane split verticaly:       <prefix> + v
pane split horizontally:    <prefix> + h

list open sessions:         <prefix> + s
list key bindings:          <prefix> + ?

enter copy mode:            <prefix> + [
paste the most recent:      <prefix> + ]

rename window:              <prefix> + ,
rename session:             <prefix> + $

reload tmux config:         <prefix> + r
source tmux config:         <prefix> + R
```

## `rex` shortcuts

Some common _rex_ shortcuts, so that I don't forget them. Prefix is ` (backtick), same as tmux

```zsh
focus neighboring pane:     ` + arrow
enter copy mode:            <S-cmd> + c
  move:                     h j k l, w b e, <C-u>/<C-d>, g/G
  search:                   / or ?, then n/N
  select char/line/block:   v / V / <C-v>
  copy and exit:            y
  exit without copying:     Esc or q
```

## `nvim` shortcuts

Some common _nvim_ shortcuts, so that I don't forget them. Sections marked with (visual) or (insert) only apply in that mode

```zsh
<leader> key:   SPACE
<C> key:        CTRL
<M> key:        Option/Alt
<S> key:        Shift

# files & search
show treeview:              <C-n>
  toggle hidden files:      H (inside treeview)
find file by name:          <C-p>
grep files:                 <leader> fg
  quote the prompt:         <C-k>
  quote and add --iglob:    <C-i>
find open buffers:          <leader> fb
find references:            <leader> fr
find keymaps:               <leader> fk
find help:                  <leader> fh
find TODOs:                 <leader> ft
feed results to quickfix:   <C-q> (inside telescope)
keymaps of current buffer:  <leader> ?

# quickfix
show quickfix list:         <leader> qf
close quickfix list:        <leader> qq
diagnostics to quickfix:    <leader> qd
errors to quickfix:         <leader> qe
TODOs to quickfix:          <leader> qt
next quickfix item:         ]q
prev quickfix item:         [q

# code
go to definition:           gd
go to implementation:       <leader> gI
go to references:           <leader> gr
code action:                <leader> ca (also visual)
rename symbol:              <leader> rn
toggle inlay hints:         <leader> th
show docs:                  <S> + k, or rest the mouse on a symbol
  pin docs popup:           click inside it, q or Esc closes it
next diagnostic:            ]d
previous diagnostic:        [d
buffer format:              <leader> bf (visual: format selection)

# completion (insert)
open menu / toggle docs:    <C-space>
next / prev item:           <Tab> / <S-Tab>
accept:                     <CR>
accept ghost text:          <Tab>
cancel:                     Esc
scroll docs:                <PageUp> / <PageDown>

# editing
redo:                       U
start / end of line:        H / L (also visual)
substitute word:            <leader> s
comment out:                <leader> / (also visual)
group number digits:        <leader> , (1234567 -> 1_234_567)
copy file path:             Y
copy path + line range:     Y (visual)
move selection down / up:   J / K (visual)
paste without yanking:      <leader> p (visual)
clear search highlights, diagnostic popup and extra cursors: Esc

# multiple cursors
add cursor, go to next match of word:       s
add cursor, go to next match of selection:  s (visual)
add cursor at every match of selection:     S (visual)
skip a match:                               q=n

# git
lazygit:                    <leader> lg
blame file:                 <leader> gb
blame line:                 <leader> gl
diff file:                  <leader> gd

# windows
move between windows/panes: <C-h> <C-j> <C-k> <C-l>
previous window:            <C-\>
decrease pane width:        -
increase pane width:        =
decrease pane height:       _
increase pane height:       +

# debugging
continue / start:           <leader> DC
disconnect:                 <leader> DD
toggle breakpoint:          <leader> DB
toggle debug view:          <leader> DT
step over / into / out:     <F10> / <F11> / <F12>

# java
organize imports:           <leader> jo
extract variable:           <leader> jv (also visual)
extract constant:           <leader> jc (also visual)
extract method:             <leader> jm (visual)
update project config:      <leader> ju
test class:                 <leader> jt
test nearest method:        <leader> jn

# misc
toggle line wrap:           <M-z>
toggle markdown rendering:  <leader> md
dismiss notifications:      <leader> nn
metals commands (scala):    <leader> mc
make it rain:               <leader> mr
diff buffer with clipboard: :DiffClipboard
clean jdtls workspaces:     :JdtlsCleanWorkspaces
run terminal command:       :term <command>

# built-in motions
go back:                    <C-o>
go forward:                 <C-i>
next word:                  w
previous word:              b
end of word:                e
find char:                  f
till char:                  t
first line of file:         gg
last line of file:          G
go to line X:               X + G
next current word:          *
prev current word:          #
increment number:           <C> + a
decrement number:           <C> + x
join lines:                 <S> + j
repeat last action:         .
```

## `nvim` plugins

Plugins are managed by the built-in `vim.pack`, see `:h vim.pack`

```zsh
update all plugins:         :packupdate (then :write to apply, :quit to discard)
update one plugin:          :packupdate <name>
review without downloading: :packupdate ++offline
remove a plugin:            :packdel <name>
remove all unused plugins:  :packdel ++all
update metals (scala):      :MetalsUpdate
```
