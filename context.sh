find . -maxdepth 5 -type f \( -name '*.rs' -o -name '*.h' -o -name '*.c' -o -name '*.toml' \) -print0 | sort -z | xargs -0 -I{} sh -c 'printf "\n// ==== %s ====\n" "{}"; cat "{}"' | vi
