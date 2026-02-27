# ==============================================================================
# MacBook Air M1 (10,1) 特定配置
# ==============================================================================
#
# 版本: 1.1.0
# 最后更新: 2025-02-27
# 变更日志:
#   - v1.1.0 (2025-02-27): 使用配置常量替代魔法数字，修复 SDK 路径脚本
#   - v1.0.0 (2024-12-01): 初始版本
#
# ==============================================================================
#
# 功能说明：
#   为 MacBookAir10,1 (2020, Apple M1) 提供特定硬件配置。
#   启用 Hyprspace 窗口管理器，安装开发者工具和创意软件。
#
# 硬件规格：
#   - 型号：MacBookAir10,1
#   - 处理器：Apple M1 (8 核 CPU, 7 核 GPU)
#   - 架构：aarch64-darwin
#   - 发布年份：2020
#   - 屏幕：13 英寸 Retina
#
# 模块结构：
#   flake.nix
#     └─ ./darwin
#         ├─ default.nix
#         └─ ./m1.nix * (本文件)
#
# 配置特点：
#   - 启用 Hyprspace 窗口管理器（平铺布局）
#   - 配置系统默认值（键盘、鼠标、Dock、Finder）
#   - 安装开发工具（Ansible、Docker、VS Code）
#   - 安装创意软件（Blender、Darktable、Handbrake）
#   - 自定义 Finder、系统偏好设置
#
# 注意事项：
#   - Hyprspace 与 yabai/skhd 不兼容（已启用）
#   - CustomUserPreferences 直接写入 plist 文件（高级配置）
#   - 部分应用已注释（按需启用）
# ==============================================================================

{ config, lib, pkgs, vars, configConstants, ... }:

{
  # ==============================================================================
  # 模块导入
  # ==============================================================================
  # 说明：导入 ./modules 目录下的所有 Nix 模块
  #   - modules 目录：包含窗口管理器、终端、Shell 等功能模块
  #   - 模块启用：通过对应的 enable 选项控制
  imports = [ ./shared-config.nix (import ./modules) ];

  # ==============================================================================
  # 系统兼容性检查
  # ==============================================================================
  config.assertions = [
    {
      assertion = lib.versionAtLeast config.system.stateVersion "22.05";
      message = "此配置需要 Nix-darwin 22.05 或更高版本。";
    }
    {
      assertion = lib.versionAtLeast config.system.darwinVersion "10.15";
      message = "此配置需要 macOS 10.15 (Catalina) 或更高版本。";
    }
  ];

  # ==============================================================================
  # Hyprspace 窗口管理器配置
  # ==============================================================================
  # 功能：启用 Hyprspace 平铺窗口管理器
  #   说明：Hyprspace 是轻量级平铺窗口管理器（基于 Hyprland）
  #   特性：
  #     - 类似 i3/yabai 的平铺布局
#     - 无需禁用 SIP（系统安全保护）
  #     - 原生 macOS 集成（Mission Control、Spaces）
  #   配置文件位置：./modules/hyprspace.nix
  hyprspace.enable = true;

  # ==============================================================================
  # 环境配置
  # ==============================================================================
  environment = {
    # 系统级软件包安装（当前为空）
    #   说明：所有常用包已通过 darwin-configuration.nix 安装
    #   添加方法：[ <package1> <package2> ]
    systemPackages = with pkgs; [
    ];
  };

  # ==============================================================================
  # Homebrew 配置
  # ==============================================================================
  homebrew = {
    # Homebrew Formula（命令行工具）
    brews = [
      "ansible"        # 自动化配置管理工具
      "ansible-lint"  # Ansible 配置文件检查工具
      "docker-compose" # Docker 容器编排工具
    ];

    # Homebrew Cask（图形应用）
    casks = [
      "adobe-creative-cloud"  # Adobe Creative Cloud（Photoshop、Premiere 等）
      "autodesk-fusion"       # Autodesk Fusion 360（3D 建模）
      # "bettertouchtool"      # 触控板/鼠标手势工具（已注释）
      "blender"               # Blender 3D 建模和渲染软件
      # "connectiq"            # Garmin Connect IQ SDK（已注释）
      "darktable"             # RAW 照片编辑软件（替代 Lightroom）
      "dbeaver-community"     # 数据库管理工具（MySQL、PostgreSQL）
      "deluge"               # BitTorrent 客户端
      "docker-desktop"        # Docker Desktop（容器化管理界面）
      "garmin-express"        # Garmin 设备管理软件
      "google-chrome"         # Google Chrome 浏览器
      "handbrake-app"        # Handbrake 视频转码软件
      "love"                 # LÖVE 2D 游戏引擎
      "local"                # Local（WordPress 本地开发环境）
      "linearmouse"           # 鼠标加速/灵敏度调节工具
      "mkvtoolnix-app"       # MKV 视频编辑工具
      # "obsidian"            # 笔记软件（已注释，可用其他工具替代）
      "ollama-app"           # Ollama 本地 LLM 运行时（AI 助手）
      "openmtp"               # Android 文件传输工具
      "orcaslicer"            # Orca Slicer（3D 打印切片软件，Prusa 替代）
      "portfolioperformance"  # Portfolio Performance（投资组合追踪）
      "httpie-desktop"        # HTTPie Desktop（API 测试工具）
      # "r-app"               # R 语言环境（已注释，可通过 Homebrew 安装）
      "raycast"              # Raycast 启动器（Alfred 替代）
      # "rstudio"             # RStudio IDE（已注释）
      "upscayl"              # AI 图像放大工具（基于 Real-ESRGAN）
      "utm"                  # UTM 虚拟机（QEMU 图形界面，支持 Windows/Linux）
      "visual-studio-code"    # Visual Studio Code 代码编辑器
      "wacom-tablet"         # Wacom 数位板驱动
      "xnviewmp"             # XnView MP 图片浏览器
    ];

    # Mac App Store 应用列表
    masApps = {
      # -----------------------------------------------------------------------
      # Safari 扩展
      # -----------------------------------------------------------------------
      # AdGuard for Safari (1440147259)
      #   功能：广告拦截、隐私保护、家长控制
      #   类型：Safari 浏览器扩展
      #   权限：网页访问权限
      "Adguard for Safari" = 1440147259;

      # Bitwarden (1352778147)
      #   功能：密码管理器和自动填充
      #   类型：Safari 浏览器扩展
      #   同步：Bitwarden Cloud、自建服务器
      "Bitwarden" = 1352778147;

      # LanguageTool - Grammar Checker (1534275760)
      #   功能：语法检查、拼写纠正、风格建议
      #   类型：Safari 浏览器扩展
      #   支持：英语、德语、法语、西班牙语等
      "LanguageTool - Grammer Checker" = 1534275760;

      # Sauce for Strava™ (1570922521)
      #   功能：Strava 运动活动分析（热力图、对比、预测）
      #   类型：Safari 浏览器扩展
      #   账户：Strava 账号（免费/高级）
      "Sauce for Strava™" = 1570922521;

      # Userscripts (1463298887)
      #   功能：Tampermonkey 脚本管理器
      #   类型：Safari 浏览器扩展
      #   用途：安装用户脚本（Grease Fork）
      "Userscripts" = 1463298887;

      # -----------------------------------------------------------------------
      # 生产力工具
      # -----------------------------------------------------------------------
      # Keynote (409183694)
      #   功能：演示文稿制作软件（Apple iWork）
      #   格式：.keynote（导出 PDF、PPTX、视频）
      #   同步：iCloud Drive
      "Keynote" = 409183694;

      # Numbers (409203825)
      #   功能：电子表格软件（Apple iWork）
      #   格式：.numbers（导出 XLSX、CSV）
      #   同步：iCloud Drive
      "Numbers" = 409203825;

      # Pages (409201541)
      #   功能：文字处理软件（Apple iWork）
      #   格式：.pages（导出 DOCX、PDF）
      #   同步：iCloud Drive
      "Pages" = 409201541;

      # -----------------------------------------------------------------------
      # 开发工具
      # -----------------------------------------------------------------------
      # Microsoft Remote Desktop (1295203466)
      #   功能：远程桌面客户端（RDP 协议）
      #   用途：连接 Windows/Linux 远程桌面
      #   特性：剪贴板共享、音频重定向、打印机映射
      "Microsoft Remote Desktop" = 1295203466;

      # Xcode (497799835)
      #   功能：Apple 集成开发环境（iOS、macOS）
      #   包含：Swift、Objective-C、Interface Builder、Simulator
      #   要求：Apple ID 签名（Xcode 协议）
      #   大小：~15 GB
      "Xcode" = 497799835;

      # -----------------------------------------------------------------------
      # 已注释的应用
      # -----------------------------------------------------------------------
      # FileZilla Pro - FTP and Client (1298486723)
      #   功能：FTP/SFTP 客户端
      #   价格：商业软件
      # "FileZilla Pro - FTP and Client" = 1298486723;

      # FileZilla Pro RemoteDrive (-2087754162)
      #   功能：文件管理器集成（Finder）
      #   注意：负 ID 可能表示已下架或特殊应用
      # "FileZilla Pro RemoteDrive" = -2087754162;
    };
  };

  # ==============================================================================
  # 系统默认值配置
  # ==============================================================================
  system = {
    defaults = {
      # -----------------------------------------------------------------------
      # NSGlobalDomain（全局系统默认值）
      # -----------------------------------------------------------------------
      NSGlobalDomain = {
        # 显示所有文件扩展名
        #   功能：显示文件类型后缀（.txt、.jpg、.nix 等）
        #   位置：访达 > 设置 > 显示所有文件扩展名
        #   影响：所有文件列表（Finder、对话框、下载）
        AppleShowAllExtensions = true;

        # 禁用自动大写
        NSAutomaticCapitalizationEnabled = false;

        # 禁用自动拼写纠正
        NSAutomaticSpellingCorrectionEnabled = false;

        # 触控板轻拍行为
        "com.apple.mouse.tapBehavior" = 1;

        # 启用触控板右键点击
        "com.apple.trackpad.enableSecondaryClick" = true;

        # Fn 键锁定（已注释）
        #   功能：Fn 键默认作为功能键（F1-F12）
        #   说明：M1 Mac 的 Fn 键行为可能不同
        # "com.apple.keyboard.fnState" = true;
      };

      # -----------------------------------------------------------------------
      # Dock 配置
      # -----------------------------------------------------------------------
      dock = {
        # 启用 Dock 自动隐藏
        autohide = true;

        # Dock 延迟显示时间
        #   单位：秒
        #   说明：鼠标移到屏幕边缘后，Dock 显示延迟
        #   - 使用常量：configConstants.dock.shortDelay
        autohide-delay = configConstants.dock.shortDelay;

        # Dock 显示/隐藏动画时间
        #   单位：秒
        #   说明：Dock 滑入/滑出动画的持续时间
        #   - 使用常量：configConstants.dock.fast
        autohide-time-modifier = configConstants.dock.fast;

        # 启用图标放大效果
        magnification = true;

        # 最小化效果
        mineffect = "scale";

        # 最小化到应用程序图标（已注释）
        # minimize-to-application = true;

        # Dock 位置
        orientation = "bottom";

        # 显示隐藏应用程序的图标
        showhidden = false;

        # 显示最近使用的应用程序
        show-recents = false;

        # Dock 图标大小
        #   - 使用常量：configConstants.dock.small
        tilesize = configConstants.dock.small;
      };

      # -----------------------------------------------------------------------
      # Finder 配置
      # -----------------------------------------------------------------------
      finder = {
        # 显示路径栏
        ShowPathbar = true;

        # 显示状态栏
        #   功能：Finder 窗口底部显示信息（项目数量、可用空间）
        #   位置：显示 > 显示状态栏
        ShowStatusBar = true;
      };

      # -----------------------------------------------------------------------
      # 触控板配置
      # -----------------------------------------------------------------------
      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
      };

      # -----------------------------------------------------------------------
      # Magic Mouse 配置
      # -----------------------------------------------------------------------
      magicmouse = {
        MouseButtonMode = "TwoButton";
      };

      # -----------------------------------------------------------------------
      # 自定义用户偏好设置
      # -----------------------------------------------------------------------
      # 说明：直接写入 plist 文件（高级配置）
      #   路径：/Users/${vars.user}/Library/Preferences/
      #   格式：<domain> = { <key> = <value>; }
      #   优势：配置 Nix-darwin 不支持的设置
      #   风险：手动修改可能导致冲突（优先级低于 Nix 配置）
      CustomUserPreferences = {
        # -----------------------------------------------------------------
        # Finder 自定义设置
        # -----------------------------------------------------------------
        "com.apple.finder" = {
          # 设置新窗口起始路径为主目录
          #   功能：打开新 Finder 窗口时默认显示用户主目录
          #   格式：file:// 协议
          NewWindowTargetPath = "file:///Users/${vars.user}/";

          # 设置新窗口目标类型
          #   可选值：
          #     - "PfHm": Home 目录
          #     - "PfDe": Desktop
          #     - "PfDo": Documents
          #     - "PfCm": Computer
          NewWindowTarget = "PfHm";

          # 设置搜索范围为当前目录
          #   功能：在 Finder 中搜索时，默认搜索当前目录
          #   可选值：
          #     - "SCcf": 当前文件夹（默认）
          #     - "SCsp": 当前文件夹及其子文件夹
          #     - "SCev": 当前卷
          #   位置：访达 > 设置 > 执行搜索时
          FXDefaultSearchScope = "SCcf";

          # 启用多标签页视图
          #   功能：双击文件夹时在标签页中打开，而非新窗口
          #   位置：访达 > 设置 > 使用标签页而非新窗口
          FinderSpawnTab = true;
        };

        # -----------------------------------------------------------------
        # Desktop Services 自定义设置
        # -----------------------------------------------------------------
        "com.apple.desktopservices" = {
          # 禁止在网络卷创建 .DS_Store 文件
          #   功能：禁止在 SMB、AFP、WebDAV 共享中创建元数据文件
          #   目的：避免污染共享文件夹（Windows、Linux）
          #   元数据：文件图标位置、窗口状态等
          DSDontWriteNetworkStores = true;

          # 禁止在 USB 卷创建 .DS_Store 文件
          #   功能：禁止在 USB 驱动器中创建元数据文件
          #   目的：避免写入 U 盘（Windows 兼容性）
          DSDontWriteUSBStores = true;
        };

        # -----------------------------------------------------------------
        # 控制中心自定义设置
        # -----------------------------------------------------------------
        # 显示电池百分比
        #   路径：/Users/${vars.user}/Library/Preferences/ByHost/
        #   功能：菜单栏电池图标显示百分比（如 87%）
        #   位置：控制中心 > 电池 > 显示百分比
        #   说明：ByHost 目录存放主机特定配置（含硬件 UUID）
        "/Users/${vars.user}/Library/Preferences/ByHost/com.apple.controlcenter".BatteryShowPercentage = true;

        # -----------------------------------------------------------------
        # 广告隐私设置
        # -----------------------------------------------------------------
        # 禁用 Apple 个性化广告
        #   功能：禁止基于 Apple 服务的广告定向
        #   位置：系统设置 > 隐私与安全性 > Apple 广告
        #   影响范围：App Store、Apple News、Apple TV
        #   说明：仅禁用个性化，不减少广告数量
        "com.apple.AdLib".allowApplePersonalizedAdvertising = false;
      };

      # -----------------------------------------------------------------------
      # 自定义系统偏好设置（已注释）
      # -----------------------------------------------------------------------
      # 说明：写入系统级 plist 文件（影响所有用户）
      #   路径：/Library/Preferences/
      #   注意：通常无需修改（Nix-darwin 已提供配置选项）
      CustomSystemPreferences = {
        # /Users/${vars.user}/Library/Preferences/
      };
    };
  };

  # ==============================================================================
  # Home Manager 用户配置
  # ==============================================================================
  home-manager.users.${vars.user} = {
    # 条件配置：仅当 Zsh 启用时执行
    #   功能：避免 Zsh 未启用时产生错误
    #   语法：lib.mkIf <condition> <config>
    programs = lib.mkIf (config.programs.zsh.enable) {
      zsh = {
        # -----------------------------------------------------------------
        # Garmin ConnectIQ SDK 路径配置
        # -----------------------------------------------------------------
        # 功能：将 Garmin ConnectIQ SDK 添加到 PATH
        #   说明：Garmin ConnectIQ 是可穿戴设备开发工具包
        #   路径来源：$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg
        #   文件内容：SDK 安装路径（如 /usr/local/garmin/...）
        #   用途：编译 Garmin 手表应用（.prg 文件）
        #
        # 脚本逻辑：
        #   1. 检查 current-sdk.cfg 文件是否存在
        #   2. 读取 SDK 路径（失败时输出警告）
        #   3. 拼接 /bin 子目录
        #   4. 添加到 PATH 环境变量
        #
        # 示例输出：
        #   export PATH=$PATH:/usr/local/garmin/connectiq-sdk/bin
        #
        # 注意事项：
        #   - 需要先安装 Garmin ConnectIQ SDK（通过 Garmin 官网）
        #   - current-sdk.cfg 文件由 SDK 安装程序生成
        #   - Nix 字符串插值需要转义空格（Application\ Support）
        #   - 使用 $() 替代反引号（现代 Shell 推荐做法）
        initContent = ''
          SDK_PATH=$(cat "$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg" 2>/dev/null || echo "")
          if [ -n "$SDK_PATH" ]; then
            export PATH="$PATH:$SDK_PATH/bin"
          fi
        '';
      };
    };
  };
}
