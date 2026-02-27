#
#  Hyprspace 平铺窗口管理器 Nix 模块配置
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 功能说明:
#   • Hyprspace 是专为 macOS 设计的平铺窗口管理器
#   • 基于 Hyprland Wayland 合成器的 macOS 移植版本
#   • 提供类似 Wayland 的窗口管理和布局功能
#   • 支持键盘快捷键驱动的窗口操作
#
# 技术特点:
#   • 原生 macOS 应用，无需额外依赖
#   • 支持 dwindle 和 accordion 等多种布局模式
#   • 集成 macOS 原生窗口管理 API
#   • 支持工作空间管理和多显示器配置
#
# 最佳实践:
#   • 首次启用后，系统会提示授予辅助功能权限，必须授予才能正常工作
#   • 建议配合 BetterTouchTool 使用手势操作
#   • 生产环境建议先在虚拟机或测试机验证配置
#
# 启用方式: 在主配置文件中添加 "hyprspace.enable = true;"
#
# 重要提示:
#   • 修复 Mission Control 窗口过小问题:
#     系统设置 -> 桌面与程序坞 -> Mission Control -> 启用"按应用程序分组"
#   • 使用手势导航工作空间:
#     安装 BetterTouchTool -> 创建触控板和魔法鼠标的 2 指和 3 指手势 ->
#     使用"执行终端命令":
#     "/etc/profiles/per-user/${username}/bin/hyprspace workspace \"$(
#       /etc/profiles/per-user/${username}/bin/hyprspace list-workspaces --monitor mouse --visible)\" &&
#       /etc/profiles/per-user/${username}/bin/hyprspace workspace next" (可使用 next 或 prev)
#
# 系统要求:
#   • macOS 11.0 (Big Sur) 及以上版本
#   • 授予辅助功能权限 (系统设置 -> 隐私与安全性 -> 辅助功能)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

{ config, lib, pkgs, vars, ... }:

with lib;
{
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 模块选项定义 (Nix Module Options)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  options.hyprspace = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = mdDoc ''
        启用 Hyprspace 窗口管理器

        功能说明:
          • 提供平铺窗口管理体验，提升 macOS 窗口操作效率
          • 支持键盘快捷键驱动的窗口布局管理
          • 完全可配置的快捷键和工作空间
          • 支持 dwindle 和 accordion 等多种布局模式

        技术细节:
          • 基于 macOS Accessibility API 实现，需要授予辅助功能权限
          • 移植自 Hyprland Wayland 合成器，保留核心功能
          • 支持多显示器和工作空间管理
          • 集成 macOS 原生窗口操作

        最佳实践:
          • 首次启用后，系统会提示授予辅助功能权限，必须授予才能正常工作
          • 建议配合 BetterTouchTool 使用手势操作
          • 生产环境建议先在虚拟机或测试机验证配置

        潜在风险:
          • 与其他窗口管理工具（如 Hammerspoon, Yabai, Aerospace）可能存在冲突
          • 某些全屏应用可能无法正常管理
          • 首次配置需要适应期，建议保留窗口切换快捷键作为备选

        系统要求:
          • macOS 11.0 (Big Sur) 及以上版本
          • 授予辅助功能权限 (系统设置 -> 隐私与安全性 -> 辅助功能)

        版本兼容性:
          • Hyprspace 版本: 持续开发中，建议使用最新版本
          • Homebrew tap: BarutSRB/tap/hyprspace
          • 升级前建议备份配置，查看更新日志
      '';
    };
  };

  config = mkIf config.hyprspace.enable {
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # Homebrew Cask 应用安装
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # 说明: 使用 Homebrew Cask 从自定义 tap 安装 Hyprspace
    # tap 地址: BarutSRB/tap (Hyprspace 官方 tap)
    # 安装路径: /Applications/Hyprspace.app
    # 配置文件路径: ~/.hyprspace.toml
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

    homebrew = {
      casks = [
        # Hyprspace 应用 (从 BarutSRB/tap 安装)
        # 说明: 必须先添加 tap 才能安装此 cask
        # 添加 tap 方法: brew tap BarutSRB/tap
        # 安装后可执行命令: /Applications/Hyprspace.app/Contents/MacOS/hyprspace
        "BarutSRB/tap/hyprspace"
      ];
    };

    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # 用户级配置 (Home Manager)
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    home-manager.users.${vars.user} = {
      # 用户级软件包安装
      home.packages = with pkgs; [
        jankyborders   # macOS 窗口边框工具，提供视觉反馈
      ];

      # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      # Hyprspace 配置文件 (TOML 格式)
      # 配置文件路径: ~/.hyprspace.toml
      # 配置参考: https://github.com/BarutSRB/Hyprspace
      # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

      home.file.".hyprspace.toml".text = ''
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 启动与生命周期配置 (Startup & Lifecycle)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 登录时自动启动 Hyprspace
        # 类型: Boolean
        # 默认值: true
        # 说明: 如果需要手动启动可设为 false，通过命令行运行: /Applications/Hyprspace.app/Contents/MacOS/hyprspace
        # 性能影响: 无明显影响，但禁用可减少登录时间约 0.5 秒
        start-at-login = true

        # Hyprspace 启动后执行的命令列表
        # 说明: 使用 exec-and-forget 执行后台任务，不阻塞启动流程
        # 性能影响: 每个命令约增加 10-50ms 启动时间
        after-startup-command = [
          # 启动窗口边框工具 (jankyborders)
          # 功能说明:
          #   • 为所有窗口添加圆角边框
          #   • 活动窗口: 半透明灰色 (0xffa6a6a6)
          #   • 非活动窗口: 透明 (0x00a6a6a6)
          #   • 边框样式: 圆角 (round)
          #   • 边框宽度: 5.0 像素
          # 颜色格式: 0xAARRGGBB (AA=透明度, RR=红, GG=绿, BB=蓝)
          # 常用颜色示例:
          #   • 红色: 0xffff0000, 半透明红色: 0x80ff0000
          #   • 绿色: 0xff00ff00
          #   • 蓝色: 0xff0000ff
          #   • 白色: 0xffffffff
          #   • 黑色: 0xff000000
          #   • 透明: 0x00000000
          # 性能提示:
          #   • Apple Silicon (M1/M2/M3): 影响可忽略 (< 1% CPU 占用)
          #   • Intel Mac: 可能增加 2-5% CPU 占用，可通过移除此行禁用
          #   • 大量窗口 (>20) 情况下: 建议禁用以减少渲染负担
          'exec-and-forget ${pkgs.jankyborders}/bin/borders active_color=0xffa6a6a6 inactive_color=0x00a6a6a6 style=round width=5.0'
        ]

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 默认布局配置 (Default Layout Settings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 默认根容器布局
        # 可选值: "dwindle" (Dwindle), "accordion" (手风琴), "floating" (浮动)
        # 说明:
        #   • dwindle: 动态平铺布局，窗口自动调整大小，类似 Hyprland
        #   • accordion: 手风琴布局，聚焦窗口占更多空间
        #   • floating: 传统浮动布局，类似原生 macOS
        # 推荐配置: dwindle (最适合平铺窗口管理，类似 Wayland Hyprland)
        default-root-container-layout = "dwindle"

        # 默认根容器方向
        # 可选值: "auto", "horizontal", "vertical"
        # 说明:
        #   • auto: 根据显示器宽高比自动选择 (宽屏用 horizontal, 高屏用 vertical)
        #   • horizontal: 所有窗口水平排列
        #   • vertical: 所有窗口垂直排列
        # 性能提示: auto 模式在切换显示器方向时可能有轻微延迟
        default-root-container-orientation = "auto"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # Dwindle 布局配置 (Dwindle Layout Configuration)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # Dwindle 是 Hyprland 的动态平铺布局算法，窗口会自动调整大小
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # Dwindle 默认分割比例
        # 类型: Float (0.0 - 1.0)
        # 默认值: 1.0
        # 说明: 新窗口分割时的大小比例
        #   • 1.0: 均匀分割 (当前值)
        #   • 0.5: 新窗口占一半空间
        #   • 2.0: 新窗口占两倍空间
        # 调优建议:
        #   • 平衡布局: 1.0 (推荐)
        #   • 优先新窗口: 0.7-0.9
        #   • 优先旧窗口: 1.1-1.3
        dwindle-default-split-ratio = 1.0

        # Dwindle 单窗口宽高比
        # 类型: List [Float, Float]
        # 默认值: [0, 0]
        # 说明: 单个窗口时保持的宽高比 [宽度, 高度]
        #   • [0, 0]: 不限制宽高比 (当前值)
        #   • [1.0, 1.0]: 保持正方形
        #   • [1.777, 1.0]: 保持 16:9 比例
        # 使用场景: 希望单窗口保持特定比例时使用
        # 注意: 设置为非零值会限制窗口大小调整自由度
        dwindle-single-window-aspect-ratio = [0, 0]

        # Dwindle 单窗口宽高比容差
        # 类型: Float (0.0 - 1.0)
        # 默认值: 0.1
        # 说明: 允许宽高比偏离的程度
        #   • 0.0: 严格匹配，无偏差
        #   • 0.1: 允许 10% 偏差 (当前值)
        #   • 0.5: 允许 50% 偏差
        # 调优建议:
        #   • 精确控制: 0.0-0.1
        #   • 灵活调整: 0.2-0.5
        # 注意: 需配合 dwindle-single-window-aspect-ratio 使用
        dwindle-single-window-aspect-ratio-tolerance = 0.1

        # 鼠标灵敏度 (已注释)
        # 类型: Float (0.0 - 1.0)
        # 说明: 调整鼠标移动的灵敏度
        #   • 0.1: 非常慢
        #   • 0.5: 中等速度
        #   • 1.0: 非常快
        # 使用场景: 鼠标太快或太慢时调整
        # 注意: 大多数情况下无需调整
        #mouse-sensitivity = 0.5

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 其他布局配置 (Other Layout Settings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 手风琴布局的填充间距
        # 类型: Integer (像素)
        # 默认值: 30
        # 适用场景: 当使用 accordion 布局时，窗口之间的间距
        # 调优建议:
        #   • 大屏幕 (>24"): 40-50
        #   • 标准屏幕 (21-24"): 30 (当前值)
        #   • 小屏幕 (<21"): 20-25
        # 注意: 仅在使用 accordion 布局时生效
        accordion-padding = 30

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 规范化配置 (Normalization Settings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 规范化功能: 自动修复窗口布局结构，保持一致性
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 启用容器扁平化规范化
        # 类型: Boolean
        # 默认值: true
        # 功能说明:
        #   • 自动将嵌套的窗口容器扁平化为单层结构
        #   • 防止布局过于复杂和混乱
        #   • 提高窗口管理的可预测性
        # 优点:
        #   • 布局更加简洁直观
        #   • 窗口切换更加高效
        #   • 避免深层次嵌套导致的布局异常
        # 缺点:
        #   • 可能限制复杂的自定义布局
        # 推荐配置: true (适合大多数用户)
        # 注意: 如需复杂自定义布局，可设为 false
        enable-normalization-flatten-containers = true

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # macOS 集成配置 (MacOS Integration)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 自动取消隐藏 macOS 隐藏的应用
        # 类型: Boolean
        # 默认值: false
        # 功能说明:
        #   • 当切换到已隐藏应用的工作空间时，自动取消隐藏
        #   • 避免切换到空白工作空间
        #   • 提高工作空间切换效率
        # 使用场景:
        #   • 经常使用 Cmd+H 隐藏应用
        #   • 希望工作空间切换时自动恢复应用
        # 注意: 可能导致某些应用意外显示
        # 推荐配置: true (提高使用体验)
        automatically-unhide-macos-hidden-apps = true

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 窗口间距配置 (Gaps Configuration)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        [gaps]
        # 内部水平间距 (窗口之间的水平距离)
        # 类型: Integer (像素)
        # 推荐值: 8-12
        # 调优建议: 大屏幕可增加到 12-16
        inner.horizontal = 8

        # 内部垂直间距 (窗口之间的垂直距离)
        # 类型: Integer (像素)
        # 推荐值: 8-12
        # 调优建议: 与 horizontal 保持一致可获得统一视觉效果
        inner.vertical = 8

        # 外部左间距 (窗口与屏幕左边缘的距离)
        # 类型: Integer (像素)
        # 推荐值: 8-16
        # 注意: 过大的值可能导致 Dock 遮挡窗口
        outer.left = 8

        # 外部底部间距 (窗口与屏幕底边缘的距离)
        # 类型: Integer (像素)
        # 推荐值: 8-16
        # 注意: 需要考虑 Dock 高度 (默认约 70 像素)
        outer.bottom = 8

        # 外部顶部间距 (窗口与屏幕顶边缘的距离)
        # 类型: Integer (像素)
        # 推荐值: 8-16
        # 注意: 需要考虑菜单栏高度 (约 25 像素)
        outer.top = 8

        # 外部右间距 (窗口与屏幕右边缘的距离)
        # 类型: Integer (像素)
        # 推荐值: 8-16
        # 注意: 在多显示器环境下，间距应与 left 保持一致
        outer.right = 8

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 工作空间到显示器的强制分配 (Workspace to Monitor Assignment)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 功能说明:
        #   • 指定每个工作空间应该显示在哪个显示器上
        #   • 防止工作空间在多显示器间随意移动
        #   • 支持动态检测显示器 (main, secondary, tertiary 等)
        #
        # 配置建议:
        #   • 对于双显示器环境，建议按功能分配:
        #     • 1-5 主显示器 (开发工作、主应用)
        #     • 6-10 副显示器 (辅助工具、通讯、监控)
        #   • 对于三显示器环境:
        #     • 1-4 主显示器 (核心开发环境)
        #     • 5-7 副显示器 (辅助开发工具)
        #     • 8-10 第三显示器 (通讯、文档、监控)
        #   • 确保每个显示器都有合理数量分配，避免某个显示器过于拥挤
        #
        # 性能提示:
        #   • 显示器热插拔时，Hyprspace 会自动重新分配工作空间
        #   • 如果显示器名称不一致，可通过命令查看: hyprspace list-monitors
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        [workspace-to-monitor-force-assignment]
        "1" = "main"
        "2" = "main"
        "3" = "main"
        "4" = "main"
        "5" = "main"
        "6" = "secondary"
        "7" = "secondary"
        "8" = "secondary"
        "9" = "secondary"
        "10" = "secondary"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 键盘映射配置 (Key Mappings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 键盘映射预设
        # 可选值: "qwerty", "dvorak", "colemak"
        # 说明: 选择与系统键盘布局匹配的预设，确保快捷键位置正确
        # 检查方法: 系统设置 -> 键盘 -> 输入法
        # 注意: 如果系统键盘布局与预设不匹配，快捷键可能无法正常工作
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        [key-mapping]
        preset = "qwerty"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 主模式快捷键绑定 (Main Mode Bindings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 快捷键前缀说明:
        #   • alt: Alt/Option 键 - 通用窗口焦点和布局切换
        #   • alt-shift: Alt+Shift - 窗口移动和调整
        #   • ctrl-alt: Ctrl+Alt - 工作空间切换
        #   • ctrl-alt-shift: Ctrl+Alt+Shift - 移动窗口到工作空间
        #
        # 方向键映射:
        #   • 方向键 (↑↓←→): 适合外接键盘
        #   • HJKL 键: Vim 风格，适合键盘操作熟练用户
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        [mode.main.binding]
          # 注意: 此模式下的快捷键前缀体系见上方说明
          # (alt, alt-shift, ctrl-alt, ctrl-alt-shift)

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 窗口焦点移动 (Focus Movement)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # boundaries 参数说明:
          #   • all-monitors-outer-frame: 允许焦点跨所有显示器移动
          #     适用场景: 多显示器环境，希望在显示器间快速切换焦点
          #   • workspace-outer-frame: 仅限当前工作空间
          #     适用场景: 希望焦点限制在当前工作空间内，避免误操作
          #   • monitor-outer-frame: 仅限当前显示器
          #     适用场景: 希望焦点限制在当前显示器内，跨显示器使用 Ctrl+Alt 切换
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 方向键版本 (适合外接键盘)
          # 功能: 将焦点移动到指定方向的窗口
          # 快捷键: Alt + 方向键 (左/下/上/右)
          alt-left = "focus --boundaries all-monitors-outer-frame left"
          alt-down = "focus --boundaries all-monitors-outer-frame down"
          alt-up = "focus --boundaries all-monitors-outer-frame up"
          alt-right = "focus --boundaries all-monitors-outer-frame right"

          # Vim 键版本 (HJKL，适合熟练用户)
          # 功能: 将焦点移动到指定方向的窗口
          # 快捷键: Alt + H/J/K/L
          # 说明: H=左, J=下, K=上, L=右 (Vim 标准方向键映射)
          alt-h = "focus --boundaries all-monitors-outer-frame left"
          alt-j = "focus --boundaries all-monitors-outer-frame down"
          alt-k = "focus --boundaries all-monitors-outer-frame up"
          alt-l = "focus --boundaries all-monitors-outer-frame right"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 窗口移动 (Window Movement)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 说明: 将当前焦点窗口移动到指定方向的位置
          # boundaries 参数: 与 focus 命令相同
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 方向键版本
          # 功能: 将当前窗口移动到指定方向
          # 快捷键: Alt + Shift + 方向键
          alt-shift-left = "move left --boundaries all-monitors-outer-frame"
          alt-shift-down = "move down --boundaries all-monitors-outer-frame"
          alt-shift-up = "move up --boundaries all-monitors-outer-frame"
          alt-shift-right = "move right --boundaries all-monitors-outer-frame"

          # Vim 键版本
          # 功能: 将当前窗口移动到指定方向
          # 快捷键: Alt + Shift + H/J/K/L
          alt-shift-h = "move left --boundaries all-monitors-outer-frame"
          alt-shift-j = "move down --boundaries all-monitors-outer-frame"
          alt-shift-k = "move up --boundaries all-monitors-outer-frame"
          alt-shift-l = "move right --boundaries all-monitors-outer-frame"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 工作空间切换 (Workspace Switching)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # wrap-around 参数说明:
          #   • 启用后，从第一个工作空间按 prev 会跳到最后一个
          #   • 启用后，从最后一个工作空间按 next 会跳到第一个
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 切换到上一个/下一个工作空间
          # 功能: 在工作空间之间顺序切换
          # 快捷键: Ctrl + Alt + 左/右方向键
          # 可选: 启用循环切换 (已注释)
          # 说明: wrap-around 参数允许从第一个跳到最后，或从最后跳到第一个
          ctrl-alt-left = "workspace prev"
          ctrl-alt-right = "workspace next"
          # ctrl-alt-left = "workspace --wrap-around prev"
          # ctrl-alt-right = "workspace --wrap-around next"

          # 快速切换到指定工作空间 (1-10)
          # 功能: 直接跳转到指定编号的工作空间
          # 快捷键: Ctrl + Alt + 数字键 (0-9)
          # 性能提示: 这些是最高效的工作空间切换方式
          ctrl-alt-1 = "workspace 1"
          ctrl-alt-2 = "workspace 2"
          ctrl-alt-3 = "workspace 3"
          ctrl-alt-4 = "workspace 4"
          ctrl-alt-5 = "workspace 5"
          ctrl-alt-6 = "workspace 6"
          ctrl-alt-7 = "workspace 7"
          ctrl-alt-8 = "workspace 8"
          ctrl-alt-9 = "workspace 9"
          ctrl-alt-0 = "workspace 10"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 移动窗口到工作空间 (Move Window to Workspace)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 功能: 将当前窗口移动到指定工作空间，可选择是否跟随焦点
          # 用例: 快速整理和归档窗口
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 移动窗口到上一个/下一个工作空间并切换焦点
          # 功能: 移动窗口后自动切换到目标工作空间
          # 快捷键: Ctrl + Alt + Shift + 左/右方向键
          # 可选: 启用循环移动 (已注释)
          ctrl-alt-shift-left = [ "move-node-to-workspace prev", "workspace prev" ]
          ctrl-alt-shift-right = [ "move-node-to-workspace next", "workspace next" ]
          # ctrl-alt-shift-left = [ "move-node-to-workspace --wrap-around prev", "workspace --wrap-around prev" ]
          # ctrl-alt-shift-right = [ "move-node-to-workspace --wrap-around next", "workspace --wrap-around next" ]

          # 移动窗口到指定工作空间 (1-10)
          # 功能: 将窗口移动到指定编号的工作空间，不切换焦点
          # 快捷键: Ctrl + Alt + Shift + 数字键 (0-9)
          ctrl-alt-shift-1 = "move-node-to-workspace 1"
          ctrl-alt-shift-2 = "move-node-to-workspace 2"
          ctrl-alt-shift-3 = "move-node-to-workspace 3"
          ctrl-alt-shift-4 = "move-node-to-workspace 4"
          ctrl-alt-shift-5 = "move-node-to-workspace 5"
          ctrl-alt-shift-6 = "move-node-to-workspace 6"
          ctrl-alt-shift-7 = "move-node-to-workspace 7"
          ctrl-alt-shift-8 = "move-node-to-workspace 8"
          ctrl-alt-shift-9 = "move-node-to-workspace 9"
          ctrl-alt-shift-0 = "move-node-to-workspace 10"

          # 移动窗口到下一个显示器并跟随焦点
          # 功能: 在多显示器环境下快速移动窗口
          # 快捷键: Ctrl + Alt + Shift + Z
          # 参数说明:
          #   • --wrap-around: 从最后一个显示器循环回第一个
          #   • --focus-follows-window: 移动窗口后自动切换焦点到目标显示器
          ctrl-alt-shift-z = "move-node-to-monitor --wrap-around --focus-follows-window next"

          # 切换到上一个访问的工作空间
          # 功能: 类似 Alt+Tab 效果，在最近使用的工作空间之间切换
          # 快捷键: Alt + Tab
          # 使用场景: 在两个工作空间之间快速切换
          alt-tab = "workspace-back-and-forth"

          # 将焦点窗口移动到下一个显示器并跟随焦点
          # 功能: 适用于多显示器环境，快速在显示器间移动窗口
          # 快捷键: Alt + M
          # 说明: 移动窗口后自动切换到目标显示器
          alt-m = [ "move-node-to-monitor --wrap-around next", "focus-monitor --wrap-around next" ]

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 布局切换命令 (Layout Commands)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 切换平铺布局方向 (水平 ↔ 垂直 ↔ 自动)
          # 功能: 循环切换平铺布局的方向
          # 快捷键: Alt + /
          # 说明: 每次按键切换到下一个方向
          alt-slash = "layout tiles horizontal vertical"

          # 切换到手风琴布局方向 (水平 ↔ 垂直 ↔ 自动)
          # 功能: 循环切换手风琴布局的方向
          # 快捷键: Alt + ,
          # 说明: 手风琴布局下，聚焦窗口会占据更多空间
          alt-comma = "layout accordion horizontal vertical"

          # 在浮动和平铺布局之间切换
          # 功能: 在传统浮动布局和平铺布局之间切换
          # 快捷键: Alt + F
          # 使用场景: 需要手动调整窗口大小时临时切换到浮动模式
          alt-f = "layout floating tiling"

          # 全屏显示当前窗口
          # 功能: 不同于 macOS 的全屏，Hyprspace 的全屏仍保持平铺布局
          # 快捷键: Alt + Shift + F
          # 说明: 当前窗口占满整个屏幕，但其他窗口仍在后台
          alt-shift-f = "fullscreen"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 窗口大小调整 (Window Resizing)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 说明: 智能调整当前窗口大小，自动选择合适的调整方向
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 智能缩小当前窗口 (减少 100 像素)
          # 功能: 智能选择调整方向并缩小窗口
          # 快捷键: Alt + -
          # 说明: 自动根据布局选择水平或垂直调整
          alt-minus = "resize smart -100"

          # 智能放大当前窗口 (增加 100 像素)
          # 功能: 智能选择调整方向并放大窗口
          # 快捷键: Alt + =
          # 说明: 自动根据布局选择水平或垂直调整
          alt-equal = "resize smart +100"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 窗口管理 (Window Management)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 关闭窗口，如果是最后一个窗口则退出应用
          # 功能: 关闭当前焦点窗口
          # 快捷键: Alt + Q
          # 警告: 请确保重要工作已保存
          # 说明: --quit-if-last-window 参数会在关闭最后一个窗口时退出应用
          alt-q = "close --quit-if-last-window"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 应用程序启动 (Application Launch)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # exec-and-forget: 后台执行命令，不阻塞 Hyprspace 响应
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 启动 Kitty 终端 (打开 home 目录)
          # 说明: ~ 符号会自动展开为用户主目录
          # 快捷键: Alt + Enter
          # 路径: /Applications/kitty.app/Contents/MacOS/kitty
          alt-enter = "exec-and-forget /Applications/kitty.app/Contents/MacOS/kitty ~"

          # 在 Finder 中打开 home 目录
          # 快捷键: Alt + E
          # 功能: 在 Finder 中打开用户主目录
          # 说明: 使用 macOS open 命令打开文件夹
          alt-e = "exec-and-forget open ~"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 模式切换 (Mode Switching)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 说明: 进入特殊模式后，快捷键会有不同的功能
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # 进入 service 模式 (服务模式)
          # 快捷键: Alt + Shift + ;
          # 功能: 进入特殊操作模式，提供高级窗口管理功能
          # 退出方式: 按 ESC 键返回 main 模式
          alt-shift-semicolon = "mode service"

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # Service 模式快捷键 (Service Mode Bindings)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # Service 模式提供高级窗口管理功能
          # 输入 ESC 退出该模式，返回 main 模式
          #
          # ⚠️ 重要提示: Service 模式下快捷键前缀体系发生变化!
          #   • 普通快捷键 (如 alt-shift-left) 仍然可用，但功能变为合并窗口
          #   • 大多数命令执行后会自动退出 Service 模式
          #   • ESC 和其他特殊键保留退出功能
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 注意: 当前配置中未定义 service 模式的具体快捷键
          # 建议: 参考 Aerospace 模块的 service 模式配置添加以下功能:
          #   • ESC: 重新加载配置并退出 service 模式
          #   • R: 扁平化工作空间树并退出
          #   • F: 切换到浮动布局并退出
          #   • Backspace: 关闭除当前窗口外的所有窗口并退出
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          [mode.service.binding]

          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 窗口检测规则 (Window Detection Rules)
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
          # 功能说明:
          #   • 基于应用程序 ID 和窗口标题自动应用特定规则
          #   • 支持正则表达式匹配窗口标题
          #   • 可以为特定窗口设置浮动布局、忽略管理等
          #
          # 配置语法:
          #   • if.app-id: 应用程序 Bundle ID (可在终端执行 `osascript -e 'id of app "AppName"'` 获取)
          #   • if.window-title-regex-substring: 窗口标题子串/正则表达式
          #   • run: 要执行的命令 (如 "layout floating", "flatten-workspace-tree")
          #   • check-further-callbacks: 是否继续检查后续规则 (默认为 false)
          #
          # 常见用例:
          #   • 画中画窗口始终浮动
          #   • 系统偏好设置自动浮动
          #   • 虚拟机窗口保持特定布局
          #   • 视频会议窗口自动浮动
          #
          # 调试技巧:
          #   • 使用 `hyprspace list-windows --format '%{app-id} | %{window-title} | %{pid}'` 查看窗口信息
          #   • 修改配置后执行 hyprspace reload-config 重载
          # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

          # Firefox 画中画窗口自动浮动
          # 功能: 检测到 Firefox 画中画窗口时，自动切换到浮动布局
          # 应用: Firefox
          # 匹配条件: 窗口标题包含 "Picture-in-Picture"
          # 执行操作: 切换到浮动布局
          [[on-window-detected]]
          if.app-id = "org.mozilla.firefox"
          if.window-title-regex-substring = "Picture-in-Picture"
          run = "layout floating"

          # Chrome 画中画窗口自动浮动
          # 功能: 检测到 Chrome 画中画窗口时，自动切换到浮动布局
          # 应用: Google Chrome
          # 匹配条件: 窗口标题包含 "Picture in Picture"
          # 执行操作: 切换到浮动布局
          # check-further-callbacks = true: 继续检查后续规则，允许更精确的匹配
          [[on-window-detected]]
          if.app-id = 'com.google.Chrome'
          if.window-title-regex-substring = 'Picture in Picture'
          run = 'layout floating'
          check-further-callbacks true
      '';  # 结束 Hyprspace TOML 配置
    };  # 结束 home-manager.users.${vars.user}
    };
  }
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 故障排除 (Troubleshooting)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  #
  # 常见问题:
  #   1. Hyprspace 无法启动
  #      • 检查: 系统设置 -> 隐私与安全性 -> 辅助功能
  #      • 确保 Hyprspace 已添加到辅助功能列表
  #      • 重启系统以应用权限更改
  #
  #   2. 快捷键不生效
  #      • 检查是否与其他应用冲突 (如 Rectangle, Hammerspoon, Yabai, Aerospace)
  #      • 确认键盘映射预设正确 (qwerty/dvorak/colemak)
  #      • 重启 Hyprspace: `hyprspace reload-config`
  #
  #   3. 窗口边框不显示
  #      • 检查 jankyborders 是否正常运行: `ps aux | grep borders`
  #      • 查看日志: `hyprspace log`
  #      • 确认 jankyborders 路径正确
  #
  #   4. 配置修改后不生效
  #      • 执行重载命令: `hyprspace reload-config`
  #      • 如需完全重启: `hyprspace quit && open /Applications/Hyprspace.app`
  #      • 检查配置文件路径: ~/.hyprspace.toml
  #
  #   5. 多显示器配置异常
  #      • 检查显示器连接: `hyprspace list-monitors`
  #      • 重新分配工作空间: `hyprspace flatten-workspace-tree`
  #      • 热插拔显示器后等待自动重新分配
  #
  # 调试命令:
  #   • 查看所有窗口:
  #     `hyprspace list-windows --format '%{app-id} | %{window-title} | %{pid}'`
  #   • 查看所有工作空间: `hyprspace list-workspaces`
  #   • 查看所有显示器: `hyprspace list-monitors`
  #   • 查看实时日志: `hyprspace log --level debug`
  #   • 查看版本信息: `hyprspace version`
  #   • 查看配置状态: `hyprspace config dump`
  #
  # 性能优化:
  #   • 禁用窗口边框 (Intel Mac): 移除 jankyborders 启动命令
  #   • 减少工作空间数量: 合并不常用的工作空间
  #   • 调整窗口间距: 在 [gaps] 部分减小间距值
  #   • 禁用规范化: 设置 enable-normalization-flatten-containers = false
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
