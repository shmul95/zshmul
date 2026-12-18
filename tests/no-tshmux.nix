# Eval-level check: zshmul is a standalone root with no tshmux dependency.
{ pkgs, self, home-manager }:
let
  inherit (pkgs) lib;

  hm = mods: home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      self.homeManagerModules.default
      {
        home.username = "tester";
        home.homeDirectory = "/home/tester";
        home.stateVersion = "24.11";
      }
    ] ++ mods;
  };

  pnames = c: map (p: p.name or (lib.getName p)) c.config.programs.zshmul.extraPackages;
  initOf = c: c.config.programs.zsh.initContent;
  lock = builtins.fromJSON (builtins.readFile "${self}/flake.lock");

  d = hm [ ];
  on = hm [ { programs.zshmul.autoStartTshmux = true; } ];
  off = hm [ { programs.zshmul.autoStartTshmux = false; } ];
  ov = hm [ {
    programs.zshmul.extraPackages = [ pkgs.ripgrep ];
    programs.zshmul.installPackage = true;
  } ];

  names = [ "enable" "installPackage" "autoStartTshmux" "extraPackages" "sessionVariables" "aliases" "extraInitContent" ];
  declared = builtins.attrNames d.options.programs.zshmul;

  results = {
    lock-no-tshmux-node = !(lock.nodes ? tshmux);
    lock-root-no-tshmux = !(lock.nodes.root.inputs ? tshmux);
    default-extrapackages-no-tshmux = lib.all (n: !(lib.hasPrefix "tshmux" n)) (pnames d) && pnames d != [ ];
    autostart-true-guard-kept = lib.hasInfix "command -v tshmux" (initOf on);
    autostart-false-evaluates = builtins.isString (initOf off);
    autostart-false-no-launch = !(lib.hasInfix "command -v tshmux" (initOf off));
    override-evaluates = builtins.length ov.config.home.packages >= 2;
    options-kept = lib.all (n: builtins.elem n declared) names;
  };
in
pkgs.runCommand "zshmul-no-tshmux-check"
  {
    nativeBuildInputs = [ pkgs.jq ];
    results = builtins.toJSON results;
    passAsFile = [ "results" ];
  }
  ''
    fail=0
    for n in $(jq -r 'to_entries[] | select(.value != true) | .key' "$resultsPath"); do
      echo "FALSE: $n"; fail=1
    done
    [ "$(jq length "$resultsPath")" -gt 0 ] || { echo "empty result set"; fail=1; }
    [ "$fail" = 0 ] || exit 1
    touch $out
  ''
