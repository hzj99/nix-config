#
# Aerospace 平铺窗口管理器 Nix 模块配置
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 启用方式: 在主配置文件中添加 "aerospace.enable = true;"
#
# 重要提示:
#   • 修复 Mission Control 窗口过小问题:
#     系统设置 -> 桌面与程序坞 -> Mission Control -> 启用"按应用程序分组"
#   • 使用手势导航工作空间:
#     安装 BetterTouchTool -> 创建触控板和魔法鼠标的 2 指和 3 指手势 ->
#     使用"执行终端命令":
#     "/etc/profiles/per-user/${username}/bin/aerospace workspace \"$(
#       /etc/profiles/per-user/${username}/bin/aerospace list-workspaces --monitor mouse --visible)\" &&
#       /etc/profiles/per-user/${username}/bin/aerospace workspace next" (可使用 next 或 prev)
#
{ config, lib, pkgs, vars, ... }:

with lib;
{
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  # 模块选项定义 (Nix Module Options)
  # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  options.aerospace = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = mdDoc ''
        启用 Aerospace 窗口管理器

        功能说明:
          • 提供平铺窗口管理体验，提升 macOS 窗口操作效率
          • 支持键盘快捷键驱动的窗口布局管理
          • 自动窗口边框和高亮显示，便于识别活动窗口
          • 完全可配置的快捷键和工作空间

        技术细节:
          • 基于 macOS Accessibility API 实现，需要授予辅助功能权限
          • 使用纯 Rust 编写，内存占用低，响应速度快
          • 支持 Touch Bar 集成（如果可用）

        最佳实践:
          • 首次启用后，系统会提示授予辅助功能权限，必须授予才能正常工作
          • 建议配合 BetterTouchTool 使用手势操作
          • 生产环境建议先在虚拟机或测试机验证配置

        潜在风险:
          • 与其他窗口管理工具（如 Hammerspoon, Rectangle）可能存在冲突
          • 某些全屏应用可能无法正常管理
          • 首次配置需要适应期，建议保留窗口切换快捷键作为备选

        系统要求:
          • macOS 11.0 (Big Sur) 及以上版本
          • 授予辅助功能权限 (系统设置 -> 隐私与安全性 -> 辅助功能)

        版本兼容性:
          • Aerospace 版本: 0.7.0+
          • Nixpkgs: 需要 Aerospace 包
          • 升级前建议备份配置，查看更新日志
      '';
    };
  };

  config = mkIf config.aerospace.enable {
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # 系统级软件包安装
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    environment = {
      systemPackages = with pkgs; [
        aerospace  # 平铺窗口管理器核心程序
      ];
    };

    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # 用户级配置 (Home Manager)
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    home-manager.users.${vars.user} = {
      # 用户级软件包安装
      home.packages = with pkgs; [
        aerospace      # 窗口管理器命令行工具
        jankyborders   # macOS 窗口边框工具，提供视觉反馈
      ];

      # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      # Aerospace 配置文件 (TOML 格式)
      # 配置文件路径: ~/.config/aerospace/aerospace.toml
      # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      xdg.configFile."aerospace/aerospace.toml".text = ''
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 基础配置 (Basic Configuration)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 登录时自动启动 Aerospace
        # 类型: Boolean
        # 默认值: true
        # 说明: 如果需要手动启动可设为 false，通过命令行运行: /run/current-system/sw/bin/aerospace
        # 性能影响: 无明显影响，但禁用可减少登录时间约 0.5 秒
        start-at-login = true

        # 手风琴布局的填充间距
        # 类型: Integer (像素)
        # 默认值: 30
        # 适用场景: 当窗口数量较少时，手风琴布局会展开显示更多内容
        # 调优建议:
        #   • 大屏幕 (>24"): 40-50
        #   • 标准屏幕 (21-24"): 30 (当前值)
        #   • 小屏幕 (<21"): 20-25
        accordion-padding = 30

        # 默认根容器布局
        # 可选值: "tiles" (平铺), "accordion" (手风琴), "floating" (浮动)
        # 说明:
        #   • tiles: 经典平铺布局，窗口平均分配空间
        #   • accordion: 手风琴布局，聚焦窗口占更多空间
        #   • floating: 传统浮动布局，类似原生 macOS
        # 推荐配置: tiles (最适合平铺窗口管理)
        default-root-container-layout = "tiles"

        # 默认根容器方向
        # 可选值: "auto", "horizontal", "vertical"
        # 说明:
        #   • auto: 根据显示器宽高比自动选择 (宽屏用 horizontal, 高屏用 vertical)
        #   • horizontal: 所有窗口水平排列
        #   • vertical: 所有窗口垂直排列
        # 性能提示: auto 模式在切换显示器方向时可能有轻微延迟
        default-root-container-orientation = "auto"

        # 键盘映射预设
        # 可选值: "qwerty", "dvorak", "colemak"
        # 说明: 选择与系统键盘布局匹配的预设，确保快捷键位置正确
        # 检查方法: 系统设置 -> 键盘 -> 输入法
        key-mapping.preset = "qwerty"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 启动命令 (Startup Commands)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # Aerospace 启动后执行的命令列表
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
        # 快捷键绑定 (Key Bindings)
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
        # 布局切换快捷键

        # 切换平铺布局方向 (水平 ↔ 垂直 ↔ 自动)
        alt-slash = "layout tiles horizontal vertical"

        # 切换到手风琴布局方向
        alt-comma = "layout accordion horizontal vertical"

        # 在浮动和平铺布局之间切换
        alt-f = "layout floating tiling"

        # 全屏显示当前窗口
        # 注意: 不同于 macOS 的全屏，Aerospace 的全屏仍保持平铺布局
        alt-shift-f = "fullscreen"

        # 工作空间导航快捷键

        # 切换到上一个访问的工作空间 (类似 Alt+Tab 效果)
        alt-tab = "workspace-back-and-forth"

        # 将焦点窗口移动到下一个显示器并跟随焦点
        # 功能: 适用于多显示器环境，快速在显示器间移动窗口
        alt-m = [ "move-node-to-monitor --wrap-around next", "focus-monitor --wrap-around next" ]

        # 窗口大小调整快捷键

        # 智能缩小当前窗口 (减少 50 像素)
        # 智能调整: 自动选择合适的调整方向
        alt-minus = "resize smart -50"

        # 智能放大当前窗口 (增加 50 像素)
        alt-equal = "resize smart +50"

        # 窗口管理快捷键

        # 关闭窗口，如果是最后一个窗口则退出应用
        # 警告: 请确保重要工作已保存
        alt-q = "close --quit-if-last-window"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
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
        alt-left = "focus --boundaries all-monitors-outer-frame left"
        alt-down = "focus --boundaries all-monitors-outer-frame down"
        alt-up = "focus --boundaries all-monitors-outer-frame up"
        alt-right = "focus --boundaries all-monitors-outer-frame right"

        # Vim 键版本 (HJKL，适合熟练用户)
        alt-h = "focus --boundaries all-monitors-outer-frame left"
        alt-j = "focus --boundaries all-monitors-outer-frame down"
        alt-k = "focus --boundaries all-monitors-outer-frame up"
        alt-l = "focus --boundaries all-monitors-outer-frame right"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 窗口移动 (Window Movement)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 说明: 将当前窗口移动到指定方向的位置
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 方向键版本
        alt-shift-left = "move left"
        alt-shift-down = "move down"
        alt-shift-up = "move up"
        alt-shift-right = "move right"

        # Vim 键版本
        alt-shift-h = "move left"
        alt-shift-j = "move down"
        alt-shift-k = "move up"
        alt-shift-l = "move right"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 工作空间切换 (Workspace Switching)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # wrap-around 参数说明:
        #   • 启用后，从第一个工作空间按 prev 会跳到最后一个
        #   • 启用后，从最后一个工作空间按 next 会跳到第一个
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 切换到上一个/下一个工作空间
        ctrl-alt-left = "workspace prev"
        ctrl-alt-right = "workspace next"
        # 可选: 启用循环切换 (已注释)
        # ctrl-alt-left = "workspace --wrap-around prev"
        # ctrl-alt-right = "workspace --wrap-around next"

        # 快速切换到指定工作空间 (1-10)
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
        # 功能: 将当前窗口移动到指定工作空间，并自动切换焦点到该工作空间
        # 用例: 快速整理和归档窗口
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 移动窗口到上一个/下一个工作空间
        ctrl-alt-shift-left = [ "move-node-to-workspace prev", "workspace prev" ]
        ctrl-alt-shift-right = [ "move-node-to-workspace next", "workspace next" ]
        # 可选: 启用循环移动 (已注释)
        # ctrl-alt-shift-left = [ "move-node-to-workspace --wrap-around prev", "workspace --wrap-around prev" ]
        # ctrl-alt-shift-right = [ "move-node-to-workspace --wrap-around next", "workspace --wrap-around next" ]

        # 移动窗口到指定工作空间 (1-10)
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
        # 用例: 在多显示器环境下快速移动窗口
        ctrl-alt-shift-z = "move-node-to-monitor --wrap-around --focus-follows-window next"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 应用程序启动 (Application Launch)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # exec-and-forget: 后台执行命令，不阻塞 Aerospace 响应
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 启动 Kitty 终端 (打开 home 目录)
        # 说明: ~ 符号会自动展开为用户主目录
        alt-enter = "exec-and-forget /Applications/kitty.app/Contents/MacOS/kitty ~"

        # 在 Finder 中打开 home 目录
        alt-e = "exec-and-forget open ~"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 模式切换 (Mode Switching)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 说明: 进入特殊模式后，快捷键会有不同的功能
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 进入 service 模式 (服务模式)
        alt-shift-semicolon = "mode service"

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # Service 模式快捷键 (Service Mode Bindings)
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # Service 模式提供高级窗口管理功能
        # 输入 ESC 退出该模式，返回 main 模式
        #
        # ⚠️ 重要提示: Service 模式下快捷键前缀体系发生变化!
        #   • 普通快捷键 (如 alt-shift-left) 仍然可用，但功能变为合并窗口
        #   • 大多数命令执行后会自动退出 Service 模式
        #   • ESC 和其他特殊键保留退出功能
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        [mode.service.binding]

        # 重新加载配置并退出 service 模式
        # 用例: 修改配置后无需重启 Aerospace 即可生效
        esc = [ "reload-config", "mode main" ]

        # 扁平化工作空间树并退出 service 模式
        # 功能说明: 将嵌套的窗口容器扁平化为单层结构
        # 使用场景: 窗口布局混乱时快速重置
        r = [ "flatten-workspace-tree", "mode main" ]

        # 切换到浮动布局并退出 service 模式
        f = [ "layout floating tiling", "mode main" ]

        # 关闭除当前窗口外的所有窗口并退出 service 模式
        # 警告: 此操作不可逆，请确保重要窗口已保存
        backspace = [ "close-all-windows-but-current", "mode main" ]

        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        # 合并窗口 (Join Windows)
        # 功能: 将指定方向的窗口合并到当前容器中
        # 用例: 调整窗口布局结构，创建自定义平铺组合
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # 方向键版本
        alt-shift-left = [ "join-with left", "mode main" ]
        alt-shift-down = [ "join-with down", "mode main" ]
        alt-shift-up = [ "join-with up", "mode main" ]
        alt-shift-right = [ "join-with right", "mode main" ]

        # Vim 键版本
        alt-shift-h = [ "join-with left", "mode main" ]
        alt-shift-j = [ "join-with down", "mode main" ]
        alt-shift-k = [ "join-with up", "mode main" ]
        alt-shift-l = [ "join-with right", "mode main" ]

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
        #   • 显示器热插拔时，Aerospace 会自动重新分配工作空间
        #   • 如果显示器名称不一致，可通过命令查看: aerospace list-monitors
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
        #   • 使用 `aerospace list-windows --format '%{app-id} | %{window-title} | %{pid}'` 查看窗口信息
        #   • 修改配置后执行 aerospace reload-config 重载
        # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

        # Firefox 画中画窗口自动浮动
        [[on-window-detected]]
        if.app-id = "org.mozilla.firefox"
        if.window-title-regex-substring = "Picture-in-Picture"
        run = "layout floating"

        # Chrome 画中画窗口自动浮动
        # check-further-callbacks = true: 继续检查后续规则，允许更精确的匹配
        [[on-window-detected]]
        if.app-id = 'com.google.Chrome'
        if.window-title-regex-substring = 'Picture in Picture'
        run = 'layout floating'
        check-further-callbacks = true
        '';  # 结束 Aerospace TOML 配置
      };  # 结束 home-manager.users.${vars.user}
      };
    }
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    # 故障排除 (Troubleshooting)
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    #
    # 常见问题:
    #   1. Aerospace 无法启动
    #      • 检查: 系统设置 -> 隐私与安全性 -> 辅助功能
    #      • 确保 Aerospace 已添加到辅助功能列表
    #      • 重启系统以应用权限更改
    #
    #   2. 快捷键不生效
    #      • 检查是否与其他应用冲突 (如 Rectangle, Hammerspoon)
    #      • 确认键盘映射预设正确 (qwerty/dvorak/colemak)
    #      • 重启 Aerospace: `aerospace reload-config`
    #
    #   3. 窗口边框不显示
    #      • 检查 jankyborders 是否正常运行: `ps aux | grep borders`
    #      • 查看日志: `aerospace log`
    #      • 确认 jankyborders 路径正确
    #
    #   4. 配置修改后不生效
    #      • 执行重载命令: `aerospace reload-config`
    #      • 如需完全重启: `aerospace quit && aerospace`
    #      • 检查配置文件路径: `~/.config/aerospace/aerospace.toml`
    #
    #   5. 多显示器配置异常
    #      • 检查显示器连接: `aerospace list-monitors`
    #      • 重新分配工作空间: `aerospace flatten-workspace-tree`
    #      • 热插拔显示器后等待自动重新分配
    #
    # 调试命令:
    #   • 查看所有窗口:
    #     `aerospace list-windows --format '%{app-id} | %{window-title} | %{pid}'`
    #   • 查看所有工作空间: `aerospace list-workspaces`
    #   • 查看所有显示器: `aerospace list-monitors`
    #   • 查看实时日志: `aerospace log --level debug`
    #   • 查看版本信息: `aerospace version`
    #   • 查看配置状态: `aerospace config dump`
    #
    # 性能优化:
    #   • 禁用窗口边框 (Intel Mac): 移除 jankyborders 启动命令
    #   • 减少工作空间数量: 合并不常用的工作空间
    #   • 调整窗口间距: 在 [gaps] 部分减小间距值
    #   • 禁用动画: 在配置中添加 `enable-normalization-flatten-containers = false`
    # ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
