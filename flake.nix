{
  description = "mini_home: tools managed by Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Deliberately NOT `inputs.nixpkgs.follows = "nixpkgs"`.
    # The numtide cache only hits when the nixpkgs rev matches theirs;
    # following ours would rebuild every agent from source.
    llm-agents.url = "github:numtide/llm-agents.nix";

    ec.url = "github:chojs23/ec";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      fenix,
      llm-agents,
      ec,
      ...
    }:
    let
      mkHome =
        {
          system,
          username,
          homeDirectory,
          jujutsuUser ? {
            name = "bzrq";
            email = "bosco.dsouza.82@gmail.com";
          },
          gitUser ? jujutsuUser,
          enableAgents ? true,
          extraPackages ? (_pkgs: [ ]),
          extraModules ? [ ],
        }:
        let
          pkgs = import nixpkgs {
            inherit system;

            config.allowUnfreePredicate =
              pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "google-chrome"
                "antigravity-ide"
              ];
          };

          agents = llm-agents.packages.${system};
          rustToolchain = fenix.packages.${system}.stable.withComponents [
            "cargo"
            "clippy"
            "rust-analyzer"
            "rust-src"
            "rustc"
            "rustfmt"
          ];
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          modules = [
            {
              home.username = username;
              home.homeDirectory = homeDirectory;

              home.packages =
                with pkgs;
                [
                  # OS Tools
                  xclip
                  xdg-utils # provides xdg-open; GCM requires it on PATH to offer browser sign-in.
                  htop
                  tmux
                  yazi # File Manager/Explorer TUI.
                  _7zz # Used by yazi's built-in extract.

                  # CLI tools
                  nono
                  (pkgs.writeShellApplication {
                    name = "nsh";
                    runtimeInputs = [ pkgs.nono ];
                    text = builtins.readFile ./helpers__via_home_manager/nsh;
                  })
                  fd
                  fzf
                  ripgrep
                  bats
                  jujutsu
                  gh
                  glab
                  gws # https://github.com/googleworkspace/cli
                  google-cloud-sdk # aka gcloud; https://nixos.wiki/wiki/Google_Cloud_SDK

                  # TUI tools
                  lazygit
                  (sc-im.override { xlsSupport = true; })

                  # Compilers, Runtimes
                  nodejs_26
                  sbcl
                  gcc
                  rustToolchain
                  tree-sitter # nvim-treesitter grammar builds; must shadow the Windows npm shim on WSL PATH
                  powershell

                  # Git Tools
                  difftastic
                  ec.packages.${system}.default

                  # Markdown
                  marksman # language server

                  # Nix Tools
                  nil # language server
                  nixfmt
                  statix

                  # Editors
                  neovim
                  emacs
                  antigravity-ide

                  # Fonts
                  nerd-fonts._0xproto
                  nerd-fonts._3270

                  # Package managers
                  pnpm

                  # Neural
                  # ollama-rocm

                  # dotfiles manager
                  stow
                ]
                ++ (pkgs.lib.optionals enableAgents [
                  # Coding Agents
                  agents.codex
                  agents.claude-code
                  agents.antigravity-cli
                  agents.pi

                  # Agentic Tools
                  agents.agent-browser
                ])
                ++ (extraPackages pkgs);

              # Initial Home Manager state version.
              # Do not change casually.
              home.stateVersion = "26.05";

              programs.direnv = {
                enable = true;
                nix-direnv.enable = true;
              };

              programs.git = {
                enable = true;

                settings = {
                  user = {
                    name = gitUser.name;
                    email = gitUser.email;
                  };
                  credential."https://github.com".helper = "!gh auth git-credential";
                  credential."https://gitlab.com".helper = "!glab auth git-credential";
                };
              };

              programs.jujutsu = {

                enable = true;

                settings = {

                  user = jujutsuUser;

                  snapshot.auto-update-stale = true;

                  ui = {
                    editor = "nvim";
                    diff-editor = [
                      "nvim"
                      "-c"
                      "DiffEditor $left $right $output"
                    ];
                    merge-editor = "ec";
                    diff-instructions = false; # To suppress the JJ-INSTRUCTIONS file that jujutsu injects into the diff editor
                  };

                  merge-tools.ec = {
                    merge-args = [
                      "$base"
                      "$left"
                      "$right"
                      "$output"
                    ];

                    merge-tool-edits-conflict-markers = true;
                    conflict-marker-style = "git";
                  };

                  remotes.origin = {

                    auto-track-bookmarks = "*";
                  };

                };
              };

              # Neovim's python3 provider (pynvim), nix-managed.
              #
              # NOT done via `programs.neovim.withPython3`: that module also generates
              # ~/.config/nvim/init.lua, and since ~/.config/nvim is a symlink into this
              # repo, the generated file overwrites our own init.lua (LazyVim then never
              # bootstraps). Instead we expose a python env at a stable path and point
              # vim.g.python3_host_prog at it from init.lua.
              #
              # Deliberately not in home.packages: that would put `python3` on PATH for
              # every shell, where it could shadow a project's uv/.venv interpreter.
              home.file.".local/share/nvim/nvim-python3".source = pkgs.python3.withPackages (
                ps: with ps; [
                  pynvim
                  jupyter
                ]
              );

              programs.chromium = {
                enable = true;
                package = pkgs.google-chrome;
              };

              xdg.mimeApps = {
                enable = pkgs.stdenv.hostPlatform.isLinux;
                defaultApplications = {
                  "text/html" = "google-chrome.desktop";
                  "x-scheme-handler/http" = "google-chrome.desktop";
                  "x-scheme-handler/https" = "google-chrome.desktop";
                  "x-scheme-handler/about" = "google-chrome.desktop";
                  "x-scheme-handler/unknown" = "google-chrome.desktop";
                };
              };

              programs.home-manager.enable = true;
            }
          ]
          ++ extraModules;
        };
    in
    {

      homeConfigurations = {
        "blinux" = mkHome {
          system = "x86_64-linux";
          username = "sage";
          homeDirectory = "/home/sage";
        };

        "klinux74" = mkHome {
          system = "x86_64-linux";
          username = "administrator";
          homeDirectory = "/home/administrator";
        };

        "klinux63" = mkHome {
          system = "x86_64-linux";
          username = "administrator";
          homeDirectory = "/home/administrator";
        };

        "klinux20" = mkHome {
          system = "x86_64-linux";
          username = "rishabh";
          homeDirectory = "/home/rishabh";
        };

        "bwsl" = mkHome {
          system = "x86_64-linux";
          username = "lolya";
          homeDirectory = "/home/lolya";
          extraPackages =
            pkgs: with pkgs; [
              beamPackages.elixir
              livebook
            ];
        };

        "dblinux" = mkHome {
          system = "x86_64-linux";
          username = "db-gmktec";
          homeDirectory = "/home/db-gmktec";
        };

        "acpm1" = mkHome {
          system = "aarch64-darwin";
          username = "anandpanchal";
          homeDirectory = "/Users/anandpanchal";
          jujutsuUser = {
            name = "anandcpanchal";
            email = "anand13394@gmail.com";
          };
          extraModules = [
            (
              { lib, pkgs, ... }:
              {
                home.activation = {
                  helloWorld = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
                    $DRY_RUN_CMD ${pkgs.powershell}/bin/pwsh -NoProfile -File ${./scripts/hello_world.ps1}
                  '';
                };
              }
            )
          ];

          extraPackages =
            pkgs: with pkgs; [
              # k8s tools
              kubernetes-helm
              beamPackages.elixir
            ];
        };

        "acpw" = mkHome {
          system = "x86_64-linux";
          username = "anand";
          homeDirectory = "/home/anand";
          jujutsuUser = {
            name = "anandcpanchal";
            email = "anand13394@gmail.com";
          };
          extraPackages =
            pkgs: with pkgs; [
              # k8s tools
              kubernetes-helm
              beamPackages.elixir
            ];
        };

        "dblinux2" = mkHome {
          system = "x86_64-linux";
          username = "db-gmktec-neo";
          homeDirectory = "/home/db-gmktec-neo";
        };

        # Example of a machine with different 'system' i.e. ARM.
        "alice@arm-machine" = mkHome {
          system = "aarch64-linux";
          username = "alice";
          homeDirectory = "/home/alice";
        };
      };
    };
}
