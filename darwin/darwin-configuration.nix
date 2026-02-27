# ==============================================================================
# macOS 主系统配置文件
# ==============================================================================
#
# 功能说明：
#   定义 macOS 系统的基础配置，包括用户环境、系统包管理、Homebrew 集成、
#   Nix 垃圾回收和 Home Manager 初始化。此配置作为主机配置的公共基础。
#
# 模块结构：
#   flake.nix
#     └─ ./darwin
#         ├─ default.nix
#         ├─ darwin-configuration.nix * (本文件)
#         └─ ./modules
#             └─ default.nix
#
# 配置继承：
#   - 模块导入：从 ./modules 目录导入所有 Nix 模块
#   - 用户配置：设置用户主目录和默认 Shell
#   - 环境变量：EDITOR 和 VISUAL 编辑器变量
#   - 系统包：通用开发工具和实用程序
#   - 程序配置：Zsh 和 Direnv 集成
#   - Homebrew：Cask 应用和 Mac App Store 应用管理
#
# 注意事项：
#   - 此配置不包含特定硬件设置（如 M1、Intel 区别）
#   - 模块中的 skhd、yabai、Hyprspace 等窗口管理器默认不启用
#   - 需要配合 vars 参数（在 flake.nix 中定义）
# ==============================================================================

{ pkgs, vars, ... }:

{
  # ==============================================================================
  # 模块导入
  # ==============================================================================
  # 说明：导入 ./modules 目录下的所有 Nix 模块
  #   - import ./modules: 返回模块列表
  #   - modules 目录：包含窗口管理器、终端、Shell 等功能模块
  #   - 模块启用：通过对应的 enable 选项控制（如 skhd.enable = true）
  imports = (import ./modules);

  # ==============================================================================
  # 用户配置
  # ==============================================================================
  users.users.${vars.user} = {
    # 设置用户主目录
    #   格式：/Users/<username>
    #   说明：macOS 标准用户目录结构
    #   用途：Home Manager 配置文件和用户数据存放位置
    home = "/Users/${vars.user}";

    # 设置用户默认 Shell
    #   格式：Nix 包路径（pkgs.zsh）
    #   说明：用户登录时启动的 Shell
    #   影响：修改 /etc/passwd 对应用户的 Shell 字段
    #   自动化：Nix-darwin 会自动调用 chsh 更改登录 Shell
    shell = pkgs.zsh;
  };

  # ==============================================================================
  # 环境配置
  # ==============================================================================
  environment = {
    # -----------------------------------------------------------------------
    # 系统环境变量
    # -----------------------------------------------------------------------
    # 说明：所有用户（包括 root）可用的环境变量
    # 优先级：低于用户级环境变量（~/.zshrc、~/.bash_profile）
    #
    # EDITOR: 命令行编辑器（用于 git commit、visudo 等）
    #   类型：字符串（可执行文件路径）
    #   示例：vim、nvim、emacs、code
    #   影响：git 默认编辑器、crontab -e、sudoedit 等
    #
    # VISUAL: 图形界面编辑器（优先级高于 EDITOR）
    #   类型：字符串（可执行文件路径）
    #   区别：当存在图形界面时使用，否则使用 EDITOR
    #   示例：code、subl、atom
    #
    # 配置来源：vars.editor（在 flake.nix 中定义）
    variables = {
      EDITOR = "${vars.editor}";
      VISUAL = "${vars.editor}";
    };

    # -----------------------------------------------------------------------
    # 系统级软件包安装
    # -----------------------------------------------------------------------
    # 说明：安装到系统路径的软件包，所有用户可用
    # 路径：/run/current-system/sw/bin/
    #   所有用户可直接调用，无需额外配置 PATH
    #
    # 包列表说明：
    #   - eza: 现代化 ls 替代工具（支持图标、Git 状态）
    #   - git: 分布式版本控制系统
    #   - iperf3: 网络性能测试工具（带宽测量）
    #   - mas: Mac App Store 命令行工具（mas search <app>）
    #   - ranger: 终端文件管理器（Vim 风格）
    #   - tldr: 简化版 man 页面（常用命令示例）
    #   - wget: 命令行下载工具
    #   - zsh-powerlevel10k: 高性能 Zsh 主题
    systemPackages = with pkgs; [
      eza              # Ls 现代化替代工具
      git              # 版本控制系统
      iperf3           # 网络性能测试工具
      mas              # Mac App Store 命令行工具
      ranger           # 终端文件管理器
      tldr             # 命令帮助工具（简化版 man）
      wget             # 命令行下载工具
      zsh-powerlevel10k # Zsh 高性能主题
    ];
  };

  # ==============================================================================
  # 程序配置
  # ==============================================================================
  programs = {
    # 启用 Zsh
    #   功能：将 Zsh 安装为系统级 Shell
    #   用途：为其他模块（如 Home Manager）提供 Zsh 支持
    #   说明：不设置默认 Shell（在 users.users 中配置）
    zsh.enable = true;

    # Direnv 配置（环境目录切换工具）
    # 功能：进入目录时自动加载环境变量（.envrc 文件）
    direnv = {
      enable = true;

      # 在 Nix Shell 中加载 Direnv
      #   功能：nix-shell 环境自动集成 Direnv
      #   说明：在 nix-shell 中进入包含 .envrc 的目录时自动应用
      #   用途：开发环境隔离（不同项目使用不同依赖）
      loadInNixShell = true;

      # 启用 nix-direnv 插件
      #   功能：缓存 Direnv 管理的 Nix 环境以加速加载
      #   原理：将 .envrc 中的 Nix 表达式编译为缓存文件
      #   性能：首次加载需 1-5 秒，后续加载 < 100ms
      #   缓存路径：~/.cache/nix/direnv/
      nix-direnv.enable = true;
    };
  };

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
  # Nix 包管理器配置
  # ==============================================================================
  nix = {
    # Nix 包来源
    #   功能：指定 Nix 版本（使用 nixpkgs 版本）
    #   说明：确保 Nix 包管理器版本与 nixpkgs 兼容
    package = pkgs.nix;

    # 垃圾回收配置
    #   功能：定期清理 Nix Store 中的旧包以释放磁盘空间
    gc = {
      # 启用自动垃圾回收
      #   功能：根据时间间隔自动执行清理
      #   说明：无需手动运行 nix-collect-garbage
      automatic = true;

      # 垃圾回收间隔
      #   格式：{ <时间单位> = <数值> }
      #   示例：interval.Day = 7 表示每 7 天执行一次
      #   可用单位：Day, Week, Month
      #   建议：7-30 天，根据磁盘空间和使用频率调整
      interval.Day = 7;

      # 垃圾回收选项
      #   格式：nix-store --gc 参数
      #   --delete-older-than 7d: 删除 7 天前创建的包
      #   替代选项：
      #     - --delete-older-than 30d: 保留 30 天内的包
      #     - --max-freed $((100*1024*1024*1024)): 释放最多 100GB
      #   影响范围：/nix/store 和 /nix/var/nix/profiles
      options = "--delete-older-than 7d";
    };

    # Nix 额外配置选项
    #   功能：通过 nix.conf 添加自定义配置
    #   格式：多行字符串（直接写入 nix.conf）
    extraOptions = ''
      # 自动优化存储
      #   功能：自动替换硬链接以节省磁盘空间
      #   说明：已禁用（使用 nix.optimise 替代）
      #   替代方案：optimise.automatic = true（见 work.nix）
      # auto-optimise-store = true

      # 启用实验性功能
      #   nix-command: 启用 nix 命令（nix build、nix develop 等）
      #   flakes: 启用 Flake 功能（声明式项目依赖管理）
      #
      # Flake 优势：
      #   - 版本锁定：flake.lock 确保依赖版本一致性
      #   - 可重现：git 提交 + flake.lock = 完整构建环境
      #   - 模块化：inputs 声明式依赖管理
      #
      # 稳定性：
      #   - 实验性功能，但在生产环境广泛使用
      #   - 计划在 Nix 3.0 中成为默认功能
      experimental-features = nix-command flakes
    '';
  };

  # ==============================================================================
  # 系统配置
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
