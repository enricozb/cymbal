{
  description = "lists symbols (types, classes, etc.) in a codebase";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    crane.url = "github:ipetkov/crane";
    fenix = {
      url = "github:nix-community/fenix/monthly";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    trix.url = "github:enricozb/trix";
    tree-sitter-cpp = {
      url = "github:tree-sitter/tree-sitter-cpp";
      flake = false;
    };
    tree-sitter-css = {
      url = "github:tree-sitter/tree-sitter-css";
      flake = false;
    };
    tree-sitter-c = {
      url = "github:tree-sitter/tree-sitter-c";
      flake = false;
    };
    tree-sitter-fish = {
      url = "github:ram02z/tree-sitter-fish";
      flake = false;
    };
    tree-sitter-go = {
      url = "github:tree-sitter/tree-sitter-go";
      flake = false;
    };
    tree-sitter-haskell = {
      url = "github:tree-sitter-grammars/tree-sitter-haskell";
      flake = false;
    };
    tree-sitter-javascript = {
      url = "github:tree-sitter/tree-sitter-javascript";
      flake = false;
    };
    tree-sitter-json = {
      url = "github:tree-sitter/tree-sitter-json";
      flake = false;
    };
    tree-sitter-kak = {
      url = "github:saifulapm/tree-sitter-kakscript";
      flake = false;
    };
    tree-sitter-lua = {
      url = "github:tree-sitter-grammars/tree-sitter-lua";
      flake = false;
    };
    tree-sitter-markdown = {
      url = "github:tree-sitter-grammars/tree-sitter-markdown";
      flake = false;
    };
    tree-sitter-nu = {
      url = "github:nushell/tree-sitter-nu";
      flake = false;
    };
    tree-sitter-ocaml = {
      url = "github:tree-sitter/tree-sitter-ocaml";
      flake = false;
    };
    tree-sitter-odin = {
      url = "github:tree-sitter-grammars/tree-sitter-odin";
      flake = false;
    };
    tree-sitter-python = {
      url = "github:tree-sitter/tree-sitter-python";
      flake = false;
    };
    tree-sitter-rust = {
      url = "github:tree-sitter/tree-sitter-rust";
      flake = false;
    };
    tree-sitter-teal = {
      url = "github:euclidianAce/tree-sitter-teal";
      flake = false;
    };
    tree-sitter-typescript = {
      url = "github:tree-sitter/tree-sitter-typescript";
      flake = false;
    };
    tree-sitter-typst = {
      url = "github:SeniorMars/tree-sitter-typst";
      flake = false;
    };
    tree-sitter-vine = {
      url = "github:VineLang/vine";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      crane,
      fenix,

      trix,
      tree-sitter-c,
      tree-sitter-cpp,
      tree-sitter-css,
      tree-sitter-fish,
      tree-sitter-go,
      tree-sitter-haskell,
      tree-sitter-javascript,
      tree-sitter-json,
      tree-sitter-kak,
      tree-sitter-lua,
      tree-sitter-markdown,
      tree-sitter-nu,
      tree-sitter-ocaml,
      tree-sitter-odin,
      tree-sitter-python,
      tree-sitter-rust,
      tree-sitter-teal,
      tree-sitter-typescript,
      tree-sitter-typst,
      tree-sitter-vine,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        rust-toolchain = fenix.packages.${system}.fromToolchainFile {
          file = ./rust-toolchain.toml;
          sha256 = "sha256-tqagmXrHoZA9Zmu2Br6n3MzvXaLkuPzKPS3NIVdNQVQ=";
        };
        craneLib = (crane.mkLib pkgs).overrideToolchain (_: rust-toolchain);
        cymbalSrc =
          let
            extraFilter =
              path:
              nixpkgs.lib.any (suffix: nixpkgs.lib.hasSuffix suffix path) [
                ".sql"
                ".snap"
              ];
          in
          nixpkgs.lib.cleanSourceWith {
            src = ./.;
            filter = path: type: (craneLib.filterCargoSources path type) || (extraFilter path);
          };
        grammar-srcs = {
          cpp = {
            src = tree-sitter-cpp;
            npmDepsHash = "sha256-e+LlXgdzNWJsZY4SkStOnyc1V8kngFColbF5tfVVg/8=";
          };
          c.src = tree-sitter-c;
          css.src = tree-sitter-css;
          fish.src = tree-sitter-fish;
          go.src = tree-sitter-go;
          haskell.src = tree-sitter-haskell;
          ivy.src = "${tree-sitter-vine}/lsp/tree-sitter-ivy";
          javascript.src = tree-sitter-javascript;
          json.src = tree-sitter-json;
          kak.src = tree-sitter-kak;
          lua.src = tree-sitter-lua;
          markdown = {
            src = tree-sitter-markdown;
            filter = [ "markdown" ];
          };
          nu.src = tree-sitter-nu;
          ocaml = {
            src = tree-sitter-ocaml;
            filter = [ "ocaml" ];
          };
          odin.src = tree-sitter-odin;
          python.src = tree-sitter-python;
          rust.src = tree-sitter-rust;
          teal.src = tree-sitter-teal;
          typescript = {
            src = tree-sitter-typescript;
            filter = [ "tsx" ];
            npmDepsHash = "sha256-C377bZ1ikMpwXD2LvEp01/a37GOh5FT0fUj8DKdTYyw=";
          };
          typst.src = tree-sitter-typst;
          vine.src = "${tree-sitter-vine}/lsp/tree-sitter-vine";
        };
        trixLib = trix.mkLib pkgs grammar-srcs;
      in
      {
        packages.default =
          let
            cargo-toml = craneLib.crateNameFromCargoToml { cargoToml = ./cymbal/Cargo.toml; };
          in
          craneLib.buildPackage {
            inherit (cargo-toml) pname version;
            src = cymbalSrc;
            nativeBuildInputs = [ trixLib.vendor ];
            preBuild = ''
              trix-vendor --dir cymbal/vendor/grammars
            '';
          };

        devShells.default = craneLib.devShell {
          packages = [
            pkgs.cargo-expand
            pkgs.nodejs_24
            pkgs.tree-sitter

            trixLib.vendor
          ];
        };

        formatter = pkgs.nixfmt-tree;
      }
    );
}
