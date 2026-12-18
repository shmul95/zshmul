# zshmul

Zsh configuration module for the cabanashmul ecosystem — shell setup that travels with you across machines.

-> Full docs: [cabanashmul.dev](https://cabanashmul.dev)
## Standalone root, no tshmux dependency

zshmul no longer has a tshmux flake input, and the bundled tshmux package is
gone from the default `extraPackages` and from the wrapper's runtime inputs.
`programs.zshmul.autoStartTshmux` is kept and stays guarded by
`command -v tshmux`, so a machine without tshmux simply gets no autostart.
Standalone users who relied on zshmul pulling tshmux must now install tshmux
themselves (or enable the tshmux module). Checks: `nix build .#checks.x86_64-linux.no-tshmux`
and `bash tests/mutate-check.sh`.
