# zsh in a My-Dune terminal: your own ~/.zshrc, then the Dune prompt. Other terminals never see this.
unset ZDOTDIR
[[ ! -r ~/.zshrc ]] || source ~/.zshrc

if (( $+functions[p10k] )); then
    # powerlevel10k: segments with slopes like dunes. 250 is sand or moonlight, set by kitty.conf and night.conf.
    typeset -g POWERLEVEL9K_{LEFT,RIGHT}_PROMPT_FIRST_SEGMENT_START_SYMBOL='\uE0BA'
    typeset -g POWERLEVEL9K_{LEFT,RIGHT}_PROMPT_LAST_SEGMENT_END_SYMBOL='\uE0B8'
    typeset -g POWERLEVEL9K_LEFT_SEGMENT_SEPARATOR='\uE0B8'
    typeset -g POWERLEVEL9K_RIGHT_SEGMENT_SEPARATOR='\uE0BA'
    typeset -g POWERLEVEL9K_VCS_BACKGROUND=4
    typeset -g POWERLEVEL9K_MULTILINE_{FIRST,NEWLINE}_PROMPT_PREFIX=
    typeset -g POWERLEVEL9K_MULTILINE_LAST_PROMPT_PREFIX='%250F❯ '
else
    PROMPT=$'\n%F{250}%~%f\n%F{250}❯%f '
fi
