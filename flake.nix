{
    description = "Dev environment for Quickshell (QtQuick / QML) on NixOS";

    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        flake-utils.url = "github:numtide/flake-utils";

        quickshell.url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
        quickshell.inputs.nixpkgs.follows = "nixpkgs";
    };

    outputs = { self, nixpkgs, flake-utils, nixvim, quickshell, ... }:
        flake-utils.lib.eachDefaultSystem (system:
            let
                pkgs = import nixpkgs { 
                    inherit system;
                    config = {
                        permittedInsecurePackages = [
                            "qtwebengine-5.15.19"
                        ];
                       
                    };
                };
            in {
                devShells.default = pkgs.mkShell {
                    name = "quickshell-dev";

                    buildInputs = with pkgs; [
                        quickshell.packages.${system}.default

                        qt6.full             # provides QtQuick, QtDeclarative, etc.
                        # qt5.qtgraphicaleffects
                        glib                 # for DBus/system integration
                        dbus

                        python313
                        python313Packages.mpd2
                        python313Packages.pillow
                    ];

                    QML_IMPORT_PATH = "${pkgs.quickshell}/bin/quickshell";
                    QML2_IMPORT_PATH = "${pkgs.quickshell}/bin/quickshell";
                    QT_QML_GENERATE_QMLLS_INI = "ON";
                };
            }
        );
}
