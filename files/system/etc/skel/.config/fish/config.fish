if status is-interactive
    fish_add_path --path $HOME/.local/bin
    alias ls='lsd'
    starship init fish | source
end
