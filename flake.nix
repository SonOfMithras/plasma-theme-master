{
  description = "Plasma Theme Master - A Qt6/C++ KDE Theme Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      pkgsFor = system: nixpkgs.legacyPackages.${system};

      mkPackage = pkgs:
        let
          runtimeTools = [
            pkgs.bash
            pkgs.coreutils
            pkgs.dconf
            pkgs.gawk
            pkgs.glib
            pkgs.gnugrep
            pkgs.gnused
            pkgs.jq
            pkgs.kdePackages.plasma-workspace
            pkgs.procps
            pkgs.python3
            pkgs.qt6Packages.qtstyleplugin-kvantum
          ];
        in
        pkgs.stdenv.mkDerivation {
          pname = "plasma-theme-master";
          version = "2.1.5";

          src = ./.;

          nativeBuildInputs = [
            pkgs.cmake
            pkgs.kdePackages.extra-cmake-modules
            pkgs.kdePackages.wrapQtAppsHook
            pkgs.pkg-config
          ];

          buildInputs = [
            pkgs.bash
            pkgs.kdePackages.kcolorscheme
            pkgs.kdePackages.kconfig
            pkgs.kdePackages.kcoreaddons
            pkgs.python3
            pkgs.qt6.qtbase
            pkgs.qt6.qtsvg
            pkgs.qt6Packages.qtstyleplugin-kvantum
          ];

          postInstall = ''
            install -Dm644 ${./plasma-theme-master.service} \
              $out/share/systemd/user/plasma-theme-master.service
            substituteInPlace $out/share/systemd/user/plasma-theme-master.service \
              --replace-fail "/usr/bin/plasma-theme-master" "$out/bin/plasma-theme-master"
          '';

          # Ensure lookandfeeltool, kvantummanager, and template hook utilities are in PATH
          qtWrapperArgs = [
            "--prefix PATH : ${pkgs.lib.makeBinPath runtimeTools}"
          ];

          meta = with pkgs.lib; {
            description = "Advanced KDE Plasma theme switcher, palette manager, and universal app themer";
            license = licenses.mit;
            maintainers = [ ];
            platforms = platforms.linux;
            mainProgram = "plasma-theme-master";
          };
        };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = pkgsFor system;
          pkg = mkPackage pkgs;
        in
        {
          default = pkg;
          plasma-theme-master = pkg;
        });

      overlays.default = final: _prev: {
        plasma-theme-master = mkPackage final;
      };

      devShells = forAllSystems (system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [ self.packages.${system}.default ];
          };
        });

      nixosModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.plasma-theme-master;
        in
        {
          options.programs.plasma-theme-master = {
            enable = lib.mkEnableOption "Plasma Theme Master";
            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
              description = "The Plasma Theme Master package to install.";
            };
            enableDaemon = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Whether to enable the Plasma Theme Master user daemon.";
            };
          };

          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ cfg.package ];

            systemd.user.services.plasma-theme-master = lib.mkIf cfg.enableDaemon {
              description = "Plasma Theme Master Daemon";
              after = [ "graphical-session.target" ];
              partOf = [ "graphical-session.target" ];
              wantedBy = [ "graphical-session.target" ];
              serviceConfig = {
                Type = "simple";
                ExecStart = "${cfg.package}/bin/plasma-theme-master daemon";
                Restart = "on-failure";
              };
            };
          };
        };

      homeManagerModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.services.plasma-theme-master;
        in
        {
          options.services.plasma-theme-master = {
            enable = lib.mkEnableOption "Plasma Theme Master";
            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
              description = "The Plasma Theme Master package to install.";
            };
            enableDaemon = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Whether to enable the Plasma Theme Master user daemon.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];

            systemd.user.services.plasma-theme-master = lib.mkIf cfg.enableDaemon {
              Unit = {
                Description = "Plasma Theme Master Daemon";
                After = [ "graphical-session.target" ];
                PartOf = [ "graphical-session.target" ];
              };
              Service = {
                Type = "simple";
                ExecStart = "${cfg.package}/bin/plasma-theme-master daemon";
                Restart = "on-failure";
              };
              Install = {
                WantedBy = [ "graphical-session.target" ];
              };
            };
          };
        };
    };
}
