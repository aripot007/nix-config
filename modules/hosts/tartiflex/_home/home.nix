{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  defaultWallpaper = "${pkgs.nixos-artwork.wallpapers.simple-dark-gray.gnomeFilePath}";
  dotfiles_dir = "${config.home.homeDirectory}/.config/nixos";
in
{
  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "aristide";
  home.homeDirectory = "/home/aristide";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Prevent home-manager from trying to write in the out-of-store config files
    sideloadInitLua = true;

    extraPackages = with pkgs; [
      ripgrep
      fd
      gcc
      gnumake
      tree-sitter
      lua-language-server
      yaml-language-server
      nil
      alejandra
      stylua
      shfmt
    ];
  };

  programs.lazygit.enable = true;
  programs.chromium.enable = true;

  # programs.obsidian = {
  #   enable = true;
  #   vaults = {
  #     "perso" = {
  #       enable = true;
  #     };
  #   };
  # };
  #
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/nvim";

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "steam-unwrapped"
      "discord"
      "terraform"
      "reaper"
    ];

  # Claude skills
  home.file.".claude/skills/nix-managed".source =
    config.lib.file.mkOutOfStoreSymlink "/home/aristide/.config/nixos/skills/";

  home.packages = with pkgs; [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
    waybar
    swaylock
    # foot
    fuzzel
    # swaync
    # swayidle
    # grim
    # slurp
    # wl-clipboard
    # clipman
    # brightnessctl
    # alsa-utils
    # pulseaudio
    wob
    discord
    alsa-utils
    libX11.dev
    flitter
    wineWow64Packages.stable
    libresplit
    prismlauncher
    # openconnect
    kubectl
    kubelogin-oidc
    fluxcd
    terraform
    k9s

    musescore
    gcc

    cargo
    rustc

    reaper
  ];

  programs.go = {
    enable = true;
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-livesplit-one
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-vaapi # optional AMD hardware acceleration
      obs-gstreamer
      obs-vkcapture
    ];
  };

  programs.kitty.enable = true;

  # i18n.inputMethod = {
  #   enable = true;
  #   type = "fcitx5";
  #   fcitx5.addons = with pkgs; [
  #     fcitx5-mozc-ut
  #     fcitx5-gtk
  #     qt6Packages.fcitx5-configtool
  #   ];
  # };
  #
  # # Would normally set this to fcitx, but kitty only supports ibus, and fcitx
  # # provides an ibus interface. Can't use ibus for e.g. QT_IM_MODULE though,
  # # because that at least breaks mumble
  # home.sessionVariables.GLFW_IM_MODULE = "ibus";

  xdg.configFile."sway/config".text = ''
    exec {
        systemctl --user import-environment
        hash dbus-update-activation-environment 2>/dev/null && dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY SWAYSOCK
    }

    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1

    set $WOBSOCK $XDG_RUNTIME_DIR/wob.sock
    exec sh -c 'rm -f "$WOBSOCK" && mkfifo "$WOBSOCK" && tail -f "$WOBSOCK" | wob'

    set $mod Mod4
    set $left h
    set $down j
    set $up k
    set $right l

    set $ws1 1
    set $ws2 2
    set $ws3 3
    set $ws4 4
    set $ws5 5
    set $ws6 6
    set $ws6 6
    set $ws7 7
    set $ws8 8
    set $ws9 9
    set $ws10 0

    # # azerty
    # set $ws1 ampersand
    # set $ws2 eacute
    # set $ws3 quotedbl
    # set $ws4 apostrophe
    # set $ws5 parenleft
    # set $ws6 minus
    # set $ws7 egrave
    # set $ws8 underscore
    # set $ws9 ccedilla
    # set $ws10 agrave


    set $term foot
    set $menu fuzzel | xargs swaymsg exec --

    exec wl-paste -t text --watch clipman store --no-persist

    output "*" bg ${defaultWallpaper} fill

    exec swayidle -w \
             timeout 300 'swaylock -f -c 000000' \
             timeout 600 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' \
             before-sleep 'swaylock -f -i ${defaultWallpaper} -u'

    input type:touchpad {
        dwt enabled
        tap enabled
        natural_scroll enabled
        middle_emulation enabled
    }

    input type:keyboard {
        xkb_layout "fr"
        xkb_variant "azerty"
        xkb_numlock enabled
        xkb_options compose:menu
    }

    input type:pointer {
        accel_profile "flat"
        pointer_accel -0.2
    }

    output "eDP-2" {
        scale 1.5
    }

    bindsym $mod+Return exec $term
    bindsym $mod+Shift+a kill
    bindsym $mod+d exec $menu
    floating_modifier $mod normal
    bindsym $mod+Shift+c reload
    bindsym $mod+Shift+e exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway? This will end your Wayland session.' -B 'Yes, exit sway' 'swaymsg exit'

    bindsym $mod+$left focus left
    bindsym $mod+$down focus down
    bindsym $mod+$up focus up
    bindsym $mod+$right focus right
    bindsym $mod+Left focus left
    bindsym $mod+Down focus down
    bindsym $mod+Up focus up
    bindsym $mod+Right focus right

    bindsym $mod+Shift+$left move left
    bindsym $mod+Shift+$down move down
    bindsym $mod+Shift+$up move up
    bindsym $mod+Shift+$right move right
    bindsym $mod+Shift+Left move left
    bindsym $mod+Shift+Down move down
    bindsym $mod+Shift+Up move up
    bindsym $mod+Shift+Right move right

    bindsym $mod+$ws1 workspace 1
    bindsym $mod+$ws2 workspace 2
    bindsym $mod+$ws3 workspace 3
    bindsym $mod+$ws4 workspace 4
    bindsym $mod+$ws5 workspace 5
    bindsym $mod+$ws6 workspace 6
    bindsym $mod+$ws7 workspace 7
    bindsym $mod+$ws8 workspace 8
    bindsym $mod+$ws9 workspace 9
    bindsym $mod+$ws10 workspace 10

    bindsym $mod+Shift+$ws1 move container to workspace 1
    bindsym $mod+Shift+$ws2 move container to workspace 2
    bindsym $mod+Shift+$ws3 move container to workspace 3
    bindsym $mod+Shift+$ws4 move container to workspace 4
    bindsym $mod+Shift+$ws5 move container to workspace 5
    bindsym $mod+Shift+$ws6 move container to workspace 6
    bindsym $mod+Shift+$ws7 move container to workspace 7
    bindsym $mod+Shift+$ws8 move container to workspace 8
    bindsym $mod+Shift+$ws9 move container to workspace 9
    bindsym $mod+Shift+$ws10 move container to workspace 10

    bindsym $mod+b splith
    bindsym $mod+v splitv
    bindsym $mod+s layout stacking
    bindsym $mod+z layout tabbed
    bindsym $mod+e layout toggle split
    bindsym $mod+f fullscreen
    bindsym $mod+Shift+space floating toggle
    bindsym $mod+space focus mode_toggle
    bindsym $mod+a focus parent
    bindsym $mod+q focus child

    bindsym $mod+plus move scratchpad
    bindsym $mod+equal scratchpad show

    mode "resize" {
        bindsym $left resize shrink width 10px
        bindsym $down resize grow height 10px
        bindsym $up resize shrink height 10px
        bindsym $right resize grow width 10px

        bindsym Left resize shrink width 10px
        bindsym Down resize grow height 10px
        bindsym Up resize shrink height 10px
        bindsym Right resize grow width 10px

        bindsym Return mode "default"
        bindsym Escape mode "default"
        bindsym $mod+r mode "default"
    }
    bindsym $mod+r mode "resize"

    bar {
        swaybar_command waybar
    }

    include ~/.config/sway/config.d/*
  '';

  xdg.configFile."sway/config.d/10-audio-brightness-control.conf".text = ''
    bindsym XF86AudioRaiseVolume exec amixer set Master 5%+ | grep -P "\\[(\\d+)%\\]" -m 1 -o | sed "s/\[\|%\]//g" >> $WOBSOCK
    bindsym XF86AudioLowerVolume exec amixer set Master 5%- | grep -P "\\[(\\d+)%\\]" -m 1 -o | sed "s/\[\|%\]//g" >> $WOBSOCK
    bindsym XF86AudioMute exec bash -c 'if [ $(amixer set Master toggle | grep -P "\\[o(n|ff)\\]" -o -m 1 | cut -b3) == "f" ]; then echo 0; else echo $(amixer get Master | grep -P "\\[(\\d+)%\\]" -m 1 -o | sed "s/\[\|%\]//g"); fi >> $WOBSOCK'

    bindsym XF86MonBrightnessDown exec brightnessctl set 5%- | sed -En 's/.*\(([0-9]+)%\).*/\1/p' >> $WOBSOCK
    bindsym XF86MonBrightnessUp exec brightnessctl set +5% | sed -En 's/.*\(([0-9]+)%\).*/\1/p' >> $WOBSOCK

    bindsym XF86KbdBrightnessUp exec brightnessctl -d "asus::kbd_backlight" set 33%+ | sed -En 's/.*\(([0-9]+)%\).*/\1/p' >> $WOBSOCK
    bindsym XF86KbdBrightnessDown exec brightnessctl -d "asus::kbd_backlight" set 33%- | sed -En 's/.*\(([0-9]+)%\).*/\1/p' >> $WOBSOCK

    bindsym XF86AudioMicMute exec pactl set-source-mute 237 toggle
  '';

  xdg.configFile."sway/config.d/15-window-rules.conf".text = ''
    for_window [class="Extension: \(Bitwarden Password Manager\).*"] floating enable
  '';

  xdg.configFile."sway/config.d/20-bg-control.conf".text = ''
    # Custom wallpaper switching removed.
    # The default NixOS wallpaper is set in the main sway config.
  '';

  xdg.configFile."sway/config.d/20-power-control.conf".text = ''
    mode "power" {
      bindsym XF86PowerOff mode "default"
      bindsym Escape mode "default"
      bindsym Return mode "default"

      bindsym $mod+Shift+r mode "default"; exec systemctl reboot
      bindsym $mod+Shift+s mode "default"; exec systemctl poweroff
      bindsym $mod+Control+r mode "default"; exec systemctl soft-reboot

      bindsym $mod+Shift+l mode "default"; exec swaylock -f -c 000000
      bindsym $mod+Control+Shift+l mode "default"; exec swaylock -f -i ${defaultWallpaper} -u
      bindsym $mod+Control+l mode "default"; exec swaylock -f -c 00000000
      bindsym $mod+Alt+l mode "default"; exec swaylock -f -i ${defaultWallpaper} -u

      bindsym $mod+Shift+v mode "default"; exec swaylock -f -c 000000; exec systemctl suspend
      bindsym $mod+Shift+u mode "default"; exec systemctl reboot --firmware-setup
    }

    bindsym XF86PowerOff mode "power"
  '';

  xdg.configFile."sway/config.d/20-workspace-rules.conf".text = ''

    # Workspace 2 - Code editors
    assign [class="(VSCodium|VisUAL2|jetbrains-pycharm|jetbrains-studio)"] 2

    # Workspace 3 - Web Browsers
    assign [app_id="(chromium|firefox-esr)"] 3
    assign [class="(Firefox-esr|Chromium)"] 3

    # Workspace 4 - Communication stuff / chat
    assign [app_id="(^thunderbird$|telegram|discord|TelegramDesktop)"] 4
    assign [class="obsidian"] 4


    # Benchmarks
    assign [title="^glmark2*"] 9
  '';

  xdg.configFile."sway/config.d/30-theme.conf".text = ''
    smart_borders on
    smart_gaps on

    gaps inner 3

    client.focused #51F077E6 #51F077E6 #2A2A2A #AE00FF
    client.unfocused #333333E6 #222222E6 #B5B5B5
    client.focused_inactive #333333E6 #5F676AE6 #FFFFFF
    client.urgent #2F343AE6 #900000E6 #FFFFFF

    set $gnome-schema org.gnome.desktop.interface

    exec_always {
      gsettings set $gnome-schema gtk-theme 'Adwaita-dark'
    }
  '';

  xdg.configFile."sway/config.d/35-screenshot.conf".text = ''
    bindsym Print exec grim -g "$(slurp -d)" - | wl-copy -t image/png
    bindsym Mod4+Shift+S exec grim -g "$(slurp -d)" - | wl-copy -t image/png
  '';

  xdg.configFile."sway/config.d/40-japanese-input.conf".text = ''
    # set -x GTK_IM_MODULE 'fcitx'
    # set -x QT_IM_MODULE 'fcitx'
    # set -x XMODIFIERS '@im=fcitx'
    # exec_always fcitx5 -d --replace
  '';

  xdg.configFile."sway/config.d/50-systemd-user.conf".text = ''
    exec systemctl --user import-environment DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP
    exec hash dbus-update-activation-environment 2>/dev/null && \
         dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP XDG_CURRENT_DESKTOP=sway
  '';

  xdg.configFile."sway/config.d/55-notifications.conf".text = ''
    exec swaync

    # Toggle control center
    bindsym $mod+Shift+n exec swaync-client -t -sw
  '';

  xdg.configFile."sway/config.d/80-transparency.conf".text = ''
    set $opacity 0.9
    for_window [class="Firefox-esr"] opacity $opacity
  '';
}
