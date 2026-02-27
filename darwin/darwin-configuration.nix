# ==============================================================================
# macOS 主系统配置文件
# ==============================================================================
#
# 版本: 1.0.0
# 最后更新: 2025-02-27
# 变更日志:
#   - v1.0.0 (2025-02-27): 重构配置结构，提取共享配置到 shared-config.nix
#   - v0.9.0 (2025-01-15): 迁移到 flake-based 配置
#   - v0.8.0 (2024-12-01): 初始版本
#
# ==============================================================================
#
# 功能说明：
#   定义 macOS 系统的基础配置，包括 Homebrew 集成、Nix 垃圾回收
#   和 Home Manager 初始化。此配置作为主机配置的公共基础。
#
# 模块结构：
#   flake.nix
#     └─ ./darwin
#         ├─ default.nix
#         ├─ darwin-configuration.nix * (本文件)
#         ├─ shared-config.nix (共享配置模块)
#         └─ ./modules
#             └─ default.nix
#
# 配置继承：
#   - 模块导入：从 ./modules 目录导入所有 Nix 模块
#   - 用户配置：通过 shared-config.nix 统一管理
#   - 环境变量：EDITOR 和 VISUAL 编辑器变量（通过 shared-config.nix）
#   - 系统包：通用开发工具和实用程序（通过 shared-config.nix）
#   - 程序配置：Zsh 和 Direnv 集成（通过 shared-config.nix）
#   - Homebrew：Cask 应用和 Mac App Store 应用管理
#
# 注意事项：
#   - 此配置不包含特定硬件设置（如 M1、Intel 区别）
#   - 模块中的 skhd、yabai、Hyprspace 等窗口管理器默认不启用
#   - 需要配合 vars 参数（在 flake.nix 中定义）
#   - 共享配置已迁移到 shared-config.nix，避免重复定义
# ==============================================================================

{ pkgs, vars, ... }:

{
  # ==============================================================================
  # 模块导入
  # ==============================================================================
  # 说明：导入共享配置和模块目录
  imports = [
    ./shared-config.nix  # 共享配置（用户、环境、程序、Nix）
    (import ./modules)   # 所有功能模块
  ];

  # ==============================================================================
  # Homebrew 配置
  # ==============================================================================
  homebrew = {
    # 启用 Homebrew 集成
    #   功能：Nix-darwin 管理 Homebrew 安装的应用
    #   说明：声明式管理 Homebrew Cask 和 Formula
    #   优势：可重现、可版本控制的 Homebrew 配置
    enable = true;

    # 激活事件配置
    #   功能：Nix rebuild 时自动执行 Homebrew 操作
    onActivation = {
      # 禁用自动升级
      #   功能：不自动升级 Homebrew 和 Formula
      #   原因：避免 rebuild 时间过长和依赖版本冲突
      #   手动升级：brew update && brew upgrade
      upgrade = false;

      # 自动清理策略
      #   功能：自动清理未使用的 Cask 和 Formula
      #   策略 "zap"：删除所有版本（包括已卸载的）
      #   替代策略：
      #     - "none": 不清理
      #     - "uninstall": 仅清理最新版本
      cleanup = "zap";
    };

    # Homebrew Cask 应用列表
    #   说明：macOS 图形应用程序（.app）
    #   安装路径：/Applications/
    #   管理方式：声明式（列表中的应用自动安装，不在列表中的自动卸载）
    #
    # 应用列表：
    #   - appcleaner: 应用卸载清理工具（删除关联文件）
    #   - betterdisplay: 显示器分辨率、刷新率调节工具
    #   - firefox: Mozilla Firefox 浏览器
    #   - jellyfin-media-player: Jellyfin 媒体播放器客户端
    #   - moonlight: NVIDIA GameStream 客户端（游戏串流）
    #   - obs: OBS Studio（直播/录屏软件）
    #   - prusaslicer: Prusa 3D 打印切片软件
    #   - stremio: 视频流媒体聚合平台
    #   - vlc: VLC 媒体播放器
    casks = [
      "appcleaner"
      "betterdisplay"
      "firefox"
      "jellyfin-media-player"
      "moonlight"
      "obs"
      "prusaslicer"
      "stremio"
      "vlc"
      # "canon-eos-utility"
    ];

    # Mac App Store 应用列表
    #   说明：通过 mas（Mac App Store CLI）安装的应用
    #   格式：<应用名称> = <App Store ID>
    #   查询方法：mas search <应用名称>
    #   签名要求：部分应用需要 Apple ID 签名
    #
    # 应用列表：
    #   - WireGuard (1451685025): VPN 客户端
    masApps = {
      "wireguard" = 1451685025;
    };
  };

  # ==============================================================================
  # Home Manager 用户配置
  # ==============================================================================
  home-manager.users.${vars.user} = {
    # Home Manager 状态版本
    #   格式："YY.MM"（NixOS/Home Manager 发布周期）
    #   功能：迁移旧配置到新格式
    #   用途：确保配置文件与 Home Manager 版本兼容
    #   更新时机：首次使用新版本 Home Manager 时自动迁移
    #   示例："22.05" 表示 2022 年 5 月发布
    home.stateVersion = "22.05";
  };

  # ==============================================================================
  # Home Manager 用户配置
  # ==============================================================================
  system = {
    # 主用户设置
    #   功能：指定主要管理用户（用于权限和配置）
    #   影响：Home Manager 配置应用到该用户
    primaryUser = vars.user;

    # Nix-darwin 状态版本
    #   格式：整数（NixOS 风格）
    #   功能：迁移旧配置到新格式
    #   说明：确保配置文件与 Nix-darwin 版本兼容
    #   更新规则：
    #     - 4: Nix-darwin 早期版本
    #     - 5: 新版本（添加了更多功能）
    #   建议：首次使用新版本时更新 stateVersion
    stateVersion = 4;
  };
}
