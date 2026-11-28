function fish_greeting

end

if status is-interactive
    # Commands to run in interactive sessions can go here
    source (/usr/bin/starship init fish --print-full-init | psub)

    zoxide init fish | source

    abbr --add sl ls
    abbr --add lls ls
    abbr --add ks ls
    abbr --add lss ls
    abbr --add gut git
    abbr --add icat 'kitten icat'
    abbr --add celar clear
    abbr --add cler clear
    abbr --add c clear
    abbr --add lcear clear
    abbr --add lcaer clear
    abbr --add claer clear

    alias cd z
end
