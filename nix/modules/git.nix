{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      alias = {
        st = "status";
        ci = "commit";
        br = "branch";
        co = "checkout";
        backport = "!f() { set -x; git cherry-pick -X ignore-space-at-eol -x \"$@\"; }; f";
        lg = "log --graph";
      };

      user = {
        name = "Vasily Gerasimov";
        email = "UgnineSirdis@ydb.tech";
      };

      core.editor = "emacs";
      fetch.prune = true;
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      protocol.version = 2;

      credential."https://github.com".helper = [
        ""
        "!${pkgs.gh}/bin/gh auth git-credential"
      ];
    };
  };
}
