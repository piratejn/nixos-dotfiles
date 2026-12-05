{ config, pkgs, inputs, ... }:

let
    username = "jackson";
    dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
    create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
    configs = {
        niri = "niri";
        alacritty = "alacritty";
        ly = "ly";
        rofi = "rofi";
    };
in

{
    home.username = "${username}";
    home.homeDirectory = "/home/${username}";
    programs.git.enable = true;
    home.stateVersion = "26.05";

    programs.bash = {
        enable = true;
        shellAliases = {
            v = "vim .";
	    pyzi = "~/Documents/pystuff/fm/dist/main";
	    reconstruct = "sudo nixos-rebuild switch --flake ."
        };

        bashrcExtra = ''
            fastfetch
        '';
    };

    services.udiskie = {
        enable = true;
        settings = {
            program_options = {
                file_manager = "${pkgs.kdePackages.dolphin}/bin/dolphin";
            };
        };
    };


    xdg.configFile = {
        "qt5ct/qt5ct.conf".text = ''
          [General]
          color_scheme_path=~/.config/qt5ct/colors/noctalia.conf
        '';

        "qt6ct/qt6ct.conf".text = ''
          [General]
          color_scheme_path=~/.config/qt6ct/colors/noctalia.conf
        '';
    }
    // builtins.mapAttrs (name: subpath: {
        source = create_symlink "${dotfiles}/${subpath}/";
        recursive = true;
    }) configs;
    

    home.packages = with pkgs; [
        swaybg
        nerd-fonts.cousine
        fastfetch
        psmisc
        pywalfox-native
        spotify-qt
        prismlauncher
    ];
}
