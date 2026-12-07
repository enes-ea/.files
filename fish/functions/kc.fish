function kc
    set -lx SHELL fish
    keychain add --eval --quiet git | source
end

