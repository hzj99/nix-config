# ==============================================================================
# MacBook Intel (8,1) 特定配置
# ==============================================================================
#
# 功能说明：
#   为 MacBook8,1 (2015, Intel Core M) 提供特定硬件配置。
#   包括系统默认值、用户环境、Homebrew 应用和系统偏好设置。
#
# 硬件规格：
#   - 型号：MacBook8,1 (A1534)
#   - 处理器：Intel Core M 1.2GHz (Broadwell)
#   - 架构：x86_64-darwin
#   - 发布年份：2015
#   - 屏幕：12 英寸 Retina
#
# 模块结构：
#   flake.nix
#     └─ ./darwin
#         ├─ default.nix
#         └─ ./intel.nix * (本文件)
#
# 配置特点：
#   - 启用 Rectangle 窗口管理器（替代 yabai/skhd）
#   - 配置系统默认值（键盘、鼠标、Dock）
#   - 安装开发者工具（Docker、Neovim、Node.js）
#   - 设置网络主机名和计算机名
#
# 注意事项：
#   - 不使用 yabai/skhd（已禁用），改用 Rectangle
#   - 系统默认值在 Nix rebuild 后自动应用（无需重启）
#   - activationScripts 修改默认 Shell（需要 chsh 权限）
# ==============================================================================

{ pkgs, vars, ... }:

{
  # ==============================================================================
  # 模块导入（已注释）
  # ==============================================================================
  # 说明：导入 ./modules 目录下的所有模块
  #   状态：已注释（在 default.nix 中手动导入）
  #   原因：选择性导入模块（kitty.nix、zsh.nix）
  #   恢复方法：取消注释，移除 default.nix 中的 extraModules
  # imports = import (./modules);

  # ==============================================================================
  # 用户配置
  # ==============================================================================
  users.users.${vars.user} = {
    # 设置用户主目录
    #   格式：/Users/<username>
    #   说明：macOS 标准用户目录结构
    home = "/Users/${vars.user}";

    # 设置用户默认 Shell
    #   格式：Nix 包路径（pkgs.zsh）
    #   说明：用户登录时启动的 Shell
    #   自动化：activationScripts.postActivation 调用 chsh 更改
    shell = pkgs.zsh;
  };

  # ==============================================================================
  # 环境配置
  # ==============================================================================
  environment = {
    # -----------------------------------------------------------------------
    # 系统环境变量
    # -----------------------------------------------------------------------
    variables = {
      EDITOR = "${vars.editor}";
      VISUAL = "${vars.editor}";
    };

    # -----------------------------------------------------------------------
    # 系统级软件包安装
    # -----------------------------------------------------------------------
    # 开发工具列表：
    #   - cargo: Rust 包管理器和构建工具
    #   - neovim: Vim 的现代化分支（Lua 插件支持）
    #   - nodejs: Node.js 运行时和 npm
    #   - python3: Python 3 解释器
    systemPackages = with pkgs; [
      cargo            # Rust 包管理器
      eza              # Ls 现代化替代工具
      git              # 版本控制系统
      neovim           # 现代化 Vim 编辑器
      nodejs           # Node.js 运行时
      python3          # Python 3 解释器
      ranger           # 终端文件管理器
      tldr             # 命令帮助工具
      wget             # 命令行下载工具
      zsh-powerlevel10k # Zsh 高性能主题
    ];
  };

  # ==============================================================================
  # 程序配置
  # ==============================================================================
  programs = {
    zsh.enable = true;
    direnv = {
      enable = true;
      loadInNixShell = true;
      nix-direnv.enable = true;
    };
  };

  # ==============================================================================
  # 网络配置
  # ==============================================================================
  networking = {
    # 计算机名称
    #   功能：设置 macOS 系统偏好设置中的"电脑名称"
    #   位置：系统偏好设置 > 共享 > 电脑名称
    #   用途：显示在 Finder 侧边栏、AirDrop、网络发现
    #   长度：最多 63 个字符
    computerName = "MacBook";

    # 主机名
    #   功能：设置网络主机名（hostname）
    #   位置：/etc/hostname
    #   用途：DNS 解析、SSH 连接、系统日志
    #   格式：小写字母、数字、连字符（符合 RFC 1123）
    #   注意：修改需要重启网络服务（sudo ifconfig <interface> down/up）
    hostName = "MacBook";
  };

  # ==============================================================================
  # 窗口管理器配置（已禁用）
  # ==============================================================================
  # 说明：Intel Mac 使用 Rectangle 替代 yabai/skhd
  #   - skhd: 热键守护进程（已禁用）
  #   - yabai: 平铺窗口管理器（已禁用）
  #
  # 原因：
  #   - MacBook 8,1 性能有限（1.2GHz Core M）
  #   - yabai 需要禁用 SIP（安全风险）
  #   - Rectangle 是轻量级替代方案（无需系统权限）
  #
  # 恢复方法：
  #   取消注释并重新构建：
  #     skhd.enable = true;
  #     yabai.enable = true;
  # skhd.enable = false;
  # yabai.enable = false;

  # ==============================================================================
  # Homebrew 配置
  # ==============================================================================
  homebrew = {
    enable = true;
    onActivation = {
      upgrade = false;
      cleanup = "zap";
    };

    # Homebrew Formula（命令行工具）
    brews = [
      "docker-compose" # Docker 容器编排工具
    ];

    # Homebrew Cask（图形应用）
    casks = [
      "aldente"        # MacBook 电池充电限制工具（保护电池健康）
      "alfred"         # 启动器和生产力工具（替代 Spotlight）
      "appcleaner"     # 应用卸载清理工具
      "docker-desktop" # Docker Desktop（容器化管理界面）
      "firefox"        # Mozilla Firefox 浏览器
      "jellyfin-media-player" # Jellyfin 媒体播放器客户端
      "moonlight"      # NVIDIA GameStream 客户端
      "obs"            # OBS Studio（直播/录屏软件）
      "rectangle"       # 窗口管理工具（yabai/skhd 轻量级替代）
      "stremio"        # 视频流媒体聚合平台
      "vlc"            # VLC 媒体播放器
      # "virtualbox"    # 虚拟机软件（已禁用）
                       # 需要签名：sudo codesign --force --deep --sign - /Applications/VirtualBox.app/Contents/Resources/VirtualBoxVM.app
    ];
  };

  # ==============================================================================
  # 系统默认值配置
  # ==============================================================================
  # 说明：配置 macOS 系统偏好设置（defaults write）
  #   位置：~/Library/Preferences/ 或 /Library/Preferences/
  #   应用时机：Nix rebuild 后自动执行（无需重启）
  #   验证命令：defaults read <domain> <key>
  system = {
    defaults = {
      # -----------------------------------------------------------------------
      # NSGlobalDomain（全局系统默认值）
      # -----------------------------------------------------------------------
      NSGlobalDomain = {
        # 键盘重复延迟
        #   功能：按住键盘时的重复延迟
        #   单位：1 = 最快（约 15ms），120 = 最慢（约 500ms）
        #   影响所有应用（Terminal、编辑器等）
        KeyRepeat = 1;

        # 禁用自动大写
        #   功能：禁用句首字母自动大写
        #   影响范围：文本输入框（Safari、Messages、Notes）
        NSAutomaticCapitalizationEnabled = false;

        # 禁用自动拼写纠正
        #   功能：禁用自动纠正拼写错误
        #   影响范围：文本输入框
        NSAutomaticSpellingCorrectionEnabled = false;

        # 启用 Fn 键锁定
        #   功能：Fn 键默认作为功能键（F1-F12）
        #   需求：硬件功能键（亮度、音量）需按 Fn+Fx
        #   位置：键盘 > 使用 F1、F2 等键作为标准功能键
        "com.apple.keyboard.fnState" = true;

        # 触控板轻拍行为
        #   功能：启用触控板轻拍（点击=按下）
        #   值含义：
        #     - 0: 禁用（仅支持按下）
        #     - 1: 启用轻拍
        #   位置：触控板 > 轻点来点击
        "com.apple.mouse.tapBehavior" = 1;

        # 启用触控板右键点击
        #   功能：双指点击 = 右键点击
        #   位置：触控板 > 辅助点击（使用两个手指）
        "com.apple.trackpad.enableSecondaryClick" = true;
      };

      # -----------------------------------------------------------------------
      # Dock 配置
      # -----------------------------------------------------------------------
      dock = {
        # 启用 Dock 自动隐藏
        #   功能：鼠标移开时隐藏 Dock
        #   位置：桌面与程序坞 > 自动隐藏和显示程序坞
        autohide = false;

        # Dock 大小（放大状态）
        #   单位：像素
        #   范围：16-128（默认 64）
        #   影响：鼠标悬停时的图标大小
        largesize = 36;

        # Dock 图标大小
        #   单位：像素
        #   范围：16-128（默认 48）
        tilesize = 24;

        # 启用图标放大效果
        #   功能：鼠标悬停时放大图标
        #   位置：桌面与程序坞 > 放大图标
        magnification = true;

        # 最小化效果
        #   可选值：
        #     - "genie": 魔法效果（吸入）
        #     - "scale": 缩放效果（默认）
        #     - "suck": 吸入效果
        mineffect = "genie";

        # Dock 位置
        #   可选值：
        #     - "bottom": 屏幕底部（默认）
        #     - "left": 屏幕左侧
        #     - "right": 屏幕右侧
        orientation = "bottom";

        # 显示隐藏应用程序的图标
        #   功能：隐藏的应用程序半透明显示
        #   位置：桌面与程序坞 > 在程序坞中显示隐藏的应用程序
        showhidden = false;

        # 显示最近使用的应用程序
        #   功能：Dock 右侧显示最近打开的应用
        #   位置：桌面与程序坞 > 在程序坞中显示最近使用的应用程序
        show-recents = false;

        # 最小化到应用程序图标
        #   功能：最小化窗口时显示应用程序图标动画
        #   位置：桌面与程序坞 > 将窗口最小化为应用程序图标
        minimize-to-application = true;
      };

      # -----------------------------------------------------------------------
      # Finder 配置
      # -----------------------------------------------------------------------
      finder = {
        # 显示所有文件（包括隐藏文件）
        #   功能：显示以 . 开头的隐藏文件
        #   快捷键：Cmd+Shift+.
        #   影响：显示 .DS_Store、.git 等
        AppleShowAllFiles = false;

        # 显示路径栏
        #   功能：Finder 窗口底部显示当前路径
        #   位置：显示 > 显示路径栏
        ShowPathbar = true;

        # 显示 Finder 退出菜单
        #   功能：允许完全退出 Finder（默认 Cmd+Q 灰色）
        #   首次使用：defaults write com.apple.finder QuitMenuItem YES && killall Finder
        QuitMenuItem = false;
      };

      # -----------------------------------------------------------------------
      # 键盘配置（已注释）
      # -----------------------------------------------------------------------
      # keyboard = {
      #   # 将 Caps Lock 映射为 Escape
      #   # 功能：Caps Lock 键 = Escape 键
      #   # 用途：Vim 用户常用配置（提升编辑效率）
      #   # 位置：键盘 > 修饰键 > Caps Lock 键 > Escape
      #   remapCapsLockToEscape = true;
      # };

      # -----------------------------------------------------------------------
      # 触控板配置
      # -----------------------------------------------------------------------
      trackpad = {
        # 启用轻拍点击
        #   功能：轻拍触控板 = 点击
        Clicking = true;

        # 启用双指右键点击
        TrackpadRightClick = true;
      };

      # -----------------------------------------------------------------------
      # Magic Mouse 配置
      # -----------------------------------------------------------------------
      magicmouse = {
        # 鼠标按钮模式
        #   可选值：
        #     - "OneButton": 单按钮模式
        #     - "TwoButton": 双按钮模式（推荐）
        #   功能：启用右键点击
        MouseButtonMode = "TwoButton";
      };

      # -----------------------------------------------------------------------
      # 自定义用户偏好设置（已注释）
      # -----------------------------------------------------------------------
      # 说明：直接写入 plist 文件（高级配置）
      #   路径：/Users/${vars.user}/Library/Preferences/
      #   格式：<domain> = { <key> = <value>; }
      #   示例：com.apple.finder = { ... }
      # CustomUserPreferences = {
      # # /Users/${vars.user}/Library/Preferences/
      # }

      # -----------------------------------------------------------------------
      # 自定义系统偏好设置（已注释）
      # -----------------------------------------------------------------------
      # CustomSystemPreferences = {
      # # /Users/${vars.user}/Library/Preferences/
      # }
    };

    # ==============================================================================
    # 激活脚本
    # ==============================================================================
    # 说明：Nix rebuild 后执行的脚本
    #   位置：/run/current-system/activation/
    #   执行顺序：preActivation -> postActivation
    #
    # postActivation: 系统激活后执行
    #   功能：执行需要权限的命令（chsh、defaults 等）
    #   示例：修改默认 Shell、加载系统偏好设置
    activationScripts.postActivation.text = ''sudo chsh -s ${pkgs.zsh}/bin/zsh'';

    # -----------------------------------------------------------------------
    # postUserActivation（已注释）
    # -----------------------------------------------------------------------
    # 功能：用户激活后执行（无需 sudo）
    #   位置：/run/current-system/activation-user/
    #   用途：重载用户级设置（无需重启/重新登录）
    #
    # activateSettings: 重载系统偏好设置
    #   功能：应用 defaults 写入的设置（无需重启）
    #   示例：Dock、Finder、系统偏好设置
    #
    # 注释原因：
    #   - 大部分设置在 Nix rebuild 后自动应用
    #   - 仅部分设置需要手动重载
    # activationScripts.postUserActivation.text = ''
    #   /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    # '';
  };

  # ==============================================================================
  # Home Manager 用户配置
  # ==============================================================================
  home-manager.users.${vars.user} = {
    home.stateVersion = "22.05";
  };

  # ==============================================================================
  # Nix 包管理器配置
  # ==============================================================================
  nix = {
    package = pkgs.nix;
    gc = {
      automatic = true;
      interval.Day = 7;
      options = "--delete-older-than 7d";
    };
    extraOptions = ''
      # auto-optimise-store = true
      experimental-features = nix-command flakes
    '';
  };

  # ==============================================================================
  # 系统配置
  # ==============================================================================
  system = {
    primaryUser = vars.user;
    stateVersion = 4;
  };
}

  nix = {
    package = pkgs.nix;
    gc = {
      automatic = true;
      interval.Day = 7;
      options = "--delete-older-than 7d";
    };
    extraOptions = ''
      # auto-optimise-store = true
      experimental-features = nix-command flakes
    '';
  };

  system = {
    primaryUser = vars.user;
    stateVersion = 4;
  };
}
