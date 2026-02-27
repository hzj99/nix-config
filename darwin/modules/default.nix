#
#  MacOS 模块集合 (MacOS Modules Collection)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 说明:
#   • 此文件列出了所有可用的 macOS 配置模块
#   • 模块需要在主机的 extraModules 中显式引入才能生效
#
# 目录结构:
#   flake.nix
#   └─ ./darwin
#       ├─ <host>.nix           (主机配置文件，如 m1.nix, work.nix)
#       └─ ./modules
#           ├─ default.nix      (本文件 - 模块列表)
#           ├─ aerospace.nix    (Aerospace 平铺窗口管理器)
#           ├─ alacritty.nix    (Alacritty 终端模拟器)
#           ├─ hyprspace.nix    (Hyprspace 平铺窗口管理器)
#           ├─ kitty.nix        (Kitty 终端模拟器)
#           ├─ skhd.nix         (skhd 窗口管理快捷键守护进程)
#           ├─ yabai.nix        (yabai 平铺窗口管理器)
#           └─ zsh.nix          (Zsh Shell 配置)
#
# 使用方法:
#   在主机配置文件的 extraModules 中引用:
#   1. 引入所有模块:
#      extraModules = [ ./modules ];
#   2. 引入单个模块:
#      extraModules = [ ./modules/kitty.nix ];
#   3. 组合多个模块:
#      extraModules = [ ./modules/kitty.nix ./modules/zsh.nix ];
#
# 注意事项:
#   • 窗口管理器模块 (aerospace/hyprspace/skhd/yabai) 互斥，只能启用一个
#   • 终端模拟器模块 (alacritty/kitty) 可以根据偏好选择其中一个
#   • 被 # 注释的模块默认不启用，需要时取消注释
#   • 模块内部通常包含 enable 选项控制功能启用状态
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

{ config, lib, ... }:
[
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 窗口管理器模块 (Window Managers)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 注意: 以下窗口管理器模块只能选择其中一个启用，否则会产生冲突
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ./aerospace.nix     # Aerospace: 基于 Rust 的平铺窗口管理器，轻量高效
  ./hyprspace.nix     # Hyprspace: Hyprland for macOS，支持 Wayland 风格的窗口管理
  ./skhd.nix          # skhd: Hammerspoon 的窗口管理快捷键守护进程
  ./yabai.nix         # yabai: 功能强大的平铺窗口管理器，与 skhd 配合使用

  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 终端模拟器模块 (Terminal Emulators)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 注意: 以下终端模拟器模块可以根据偏好选择其中一个启用
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ./alacritty.nix     # Alacritty: 基于 OpenGL 的终端模拟器，高性能
  ./kitty.nix         # Kitty: 基于 GPU 的终端模拟器，支持标签页和会话管理

  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # Shell 配置模块 (Shell Configuration)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ./zsh.nix           # Zsh: Z Shell 配置，包含 oh-my-zsh、插件和主题

  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 编辑器配置模块 (Editor Configuration)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ../../modules/editors/nvim.nix    # Neovim: 跨平台的高级 Vim 文本编辑器配置

  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 窗口管理器互斥性检查模块
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 功能：检测多个窗口管理器是否同时启用，并在配置冲突时发出警告
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ({ config, lib, ... }:
  {
    config.warnings = let
      enabledWMs = lib.filterAttrs (n: v: v.enable) {
        aerospace = config.aerospace.enable or false;
        hyprspace = config.hyprspace.enable or false;
        skhd = config.skhd.enable or false;
        yabai = config.yabai.enable or false;
      };
      enabledWMList = lib.attrNames enabledWMs;
    in lib.mkIf (lib.length enabledWMList > 1) [
      "错误：已启用多个窗口管理器：${lib.concatStringsSep ", " enabledWMList}。请仅启用其中一个以避免冲突。"
    ];
  })
]
