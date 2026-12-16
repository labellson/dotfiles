{
  description = "My current dotfiles";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nfsm-flake = {
      url = "github:gvolpe/nfsm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      # we pin to cachix branch, because it always points to the latest cached
      # commit
      url = "github:noctalia-dev/noctalia/cachix";
      # we don't follow nixpkgs because this will invalidate the cache
    };
    voxtype = {
      url = "github:peteonrails/voxtype";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-secrets = {
      url = "git+ssh://git@codeberg.org/labellson/nix-secrets.git";
      flake = false;
    };
    nix-work-secrets = {
      url = "git+ssh://git@gitlab.lelyonline.com/daniel.lagunasoto/nix-work-secrets.git";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, nixpkgs-unstable, ...}@inputs:
    let
      # path to this repository. I use this to symlink config files to the
      # existing ones in this folder.
      symlinkRoot = "/home/labellson/.dotfiles";
      # set of helper functions I pass to other modules
      dlsFuncs = {
        # make helper functions to link files
        toSrcFile = name: "${symlinkRoot}/${name}";

        # I have not found a better name to this make* functions
        # these functions create attrSets to files outside of the nix store
        makeLink = mkOutOfStoreSymlink: (name: mkOutOfStoreSymlink (dlsFuncs.toSrcFile name));
        makeLinkFile = mkOutOfStoreSymlink: (name: {
          ${name}.source = (dlsFuncs.makeLink mkOutOfStoreSymlink) name;
        });
        mkLink = mkOutOfStoreSymlink: (name: mkOutOfStoreSymlink (dlsFuncs.toSrcFile name));
        # TODO: migrate from this function to the new mkSymlinkPath
        mkSymlink = mkOutOfStoreSymlink: (name: {
          ${name} = {
            source = (dlsFuncs.mkLink mkOutOfStoreSymlink) name;
            # link directories recursively. Has no effects on files
            recursive = true;
          };
        });

        # After some time thinking this allows me to pass relative paths to real
        # dotfiles in the repo. This way I always know if I'm passing a
        # real dotfile or not
        mkSymlinkPath = mkOutOfStoreSymlink: lib: self: (path:
        let
          pathStr =
            if builtins.pathExists path
            then toString path
            # "${path}" already gives a nice error by itself. The throw is
            # actually not necessary, but the intention of the code looks
            # clear this way
            else throw "${path} does not exists";
          storeBasePathStr = "${toString self}/";
          name = lib.removePrefix storeBasePathStr pathStr;
        in
        {
          ${name} = {
            source = (dlsFuncs.mkLink mkOutOfStoreSymlink) name;
            # link directories recursively. Has no effects on files
            recursive = true;
          };
        });
      };

      pkgsUnstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      vars = {
        user = "labellson";
      };

      mkHomeManagerConfiguration =
        {
          path,
          extraModules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          extraSpecialArgs = {
            inherit inputs pkgsUnstable dlsFuncs vars;
            # .json file containing non sensible info but things I do not want
            # public. It will be saved in the nix store but I do not care much
            # about it
            privateConfig = builtins.fromJSON (builtins.readFile "${builtins.toString inputs.nix-secrets}/private.json");
            privateWorkConfig = builtins.fromJSON (builtins.readFile "${builtins.toString inputs.nix-work-secrets}/private.json");
          };
          pkgs = nixpkgs-unstable.legacyPackages.x86_64-linux;
          modules = [
            ./home-manager/common
            ./hosts/common
            path
          ]
          ++ extraModules;
        };
    in
    {
      # Standalone home-manager configuration entrypoint
      # Available through 'home-manager --flake .#your-username@your-hostname'
      homeConfigurations = {
        "labellson@nostromo" = mkHomeManagerConfiguration {
          path = ./hosts/nostromo;
        };
        # work laptop
        "labellson@lelypop" = mkHomeManagerConfiguration {
          path = ./hosts/lelypop;
        };
        # motherbase pc
        "labellson@sulaco" = mkHomeManagerConfiguration {
            path = ./hosts/sulaco;
        };
        "labellson@xiaoyue" = mkHomeManagerConfiguration {
          path = ./hosts/xiaoyue;
        };
      };
    };

    nixConfig = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };
}
