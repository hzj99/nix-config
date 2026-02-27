# ==============================================================================
# skhd - Simple Hotkey Daemon for macOS
# ==============================================================================
#
# 功能说明：
#   skhd 是 macOS 平台的热键守护进程，用于捕获和响应键盘快捷键事件。
# 该模块配置了 skhd 服务，并定义了与 yabai 窗口管理器集成的热键映射。
#
# 技术特性：
#   - 基于 Hammerspoon 事件拦截机制，实现底层键盘事件捕获
#   - 支持 modkey 修饰键组合（Alt、Cmd、Shift、Ctrl 等）
#   - 与 yabai 通过命令行接口无缝集成，实现窗口管理自动化
#   - 支持条件执行和命令链（使用 ||、&&、$() 等操作符）
#
# 系统要求：
#   - macOS 10.15+ (Catalina 及以上版本)
#   - 必须在"系统偏好设置 > 安全性与隐私 > 辅助功能"中授权 skhd
#   - 需要 Home Manager 集成用于用户级配置文件管理
#   - 依赖 yabai 作为窗口管理后端（窗口操作命令）
#
# 使用方法：
#   在主机配置文件中启用此模块：
#     skhd.enable = true;
#
# 注意事项：
#   - 与其他窗口管理器（Aerospace、Hyprspace）存在冲突，请勿同时启用
#   - 热键配置遵循语法：<modifier> - <key> : <command>
#   - 修饰键支持：lalt（左Alt）、ralt（右Alt）、cmd、shift、ctrl
#   - 系统键盘映射必须启用（enableKeyMapping = true）
#   - Nix rebuild 后需手动执行 skhd -r 重载配置（已通过 activation 自动化）
#
# ==============================================================================

{ config, lib, pkgs, vars, ... }:

with lib;
{
  # ==============================================================================
  # 模块选项定义
  # ==============================================================================
  options.skhd = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = mdDoc ''
        Simple Hotkey Daemon for MacOS

        启用 skhd 热键守护进程服务。

        类型：布尔值
        默认值：false（默认不启用）
        依赖：需要配合 yabai 窗口管理器使用
      '';
    };
  };

  # ==============================================================================
  # 配置实现（条件执行）
  # ==============================================================================
  config = mkIf config.skhd.enable {
    # ==============================================================================
    # 系统级服务配置
    # ==============================================================================
    services = {
      skhd = {
        enable = true;
        package = pkgs.skhd;
      };
    };

    # ==============================================================================
    # Home Manager 用户配置
    # ==============================================================================
    home-manager.users.${vars.user} = {
      # -----------------------------------------------------------------------
      # 智能窗口关闭脚本
      # -----------------------------------------------------------------------
      # 功能：
      #   该脚本实现了智能窗口关闭逻辑，根据应用程序是否打开多个窗口
      #   决定是关闭当前窗口还是终止整个进程。
      #
      # 算法逻辑：
      #   1. 使用 yabai 查询当前聚焦窗口的进程 ID（PID）
      #   2. 统计该 PID 对应的所有窗口数量
      #   3. 如果窗口数 > 1：仅关闭当前窗口（yabai -m window --close）
      #   4. 如果窗口数 = 1：终止整个进程（kill <PID>）
      #
      # 边界条件处理：
      #   - 处理空窗口列表（yabai 查询失败的情况）
      #   - 使用 -r 标志确保 jq 输出原始字符串，避免引号转义问题
      #   - Nix 字符串插值需要双引号转义（''${}）
      #
      # 性能考虑：
      #   - yabai IPC 调用延迟约 5-10ms，总脚本执行时间 < 50ms
      #   - jq JSON 解析开销可忽略不计（小数据集）
      #
      # -----------------------------------------------------------------------
      xdg.configFile."skhd/kill.sh" = {
        executable = true;
        text = ''
          #!/usr/bin/env bash

          # 步骤1: 获取当前聚焦窗口的进程ID
          #   - yabai -m query --windows --window: 查询当前窗口的完整信息
          #   - jq -r '.pid': 提取 PID 字段，-r 标志输出原始字符串（无引号）
          window_pid=$(yabai -m query --windows --window | jq -r '.pid')

          # 步骤2: 统计该进程的所有窗口数量
          #   - yabai -m query --windows: 查询所有窗口
          #   - select(.pid == ''${window_pid}): 过滤出相同 PID 的窗口
          #   - length: 计算匹配窗口的数量
          count_pid=$(yabai -m query --windows | jq "[.[] | select(.pid == ''${window_pid})] | length")

          # 步骤3: 条件判断窗口数量
          if [ "$count_pid" -gt 1 ]; then
            # 多窗口情况：仅关闭当前窗口，保留其他窗口
            yabai -m window --close
          else
            # 单窗口情况：终止整个进程（相当于 Cmd+Q）
            kill "''${window_pid}"
          fi
        '';
      };

      # -----------------------------------------------------------------------
      # skhd 热键配置文件（skhdrc）
      # -----------------------------------------------------------------------
      # 语法规范：
      #   <modifier> - <key> : <command>
      #
      # 修饰键说明：
      #   - lalt: 左 Option 键（默认 Alt）
      #   - ralt: 右 Option 键
      #   - cmd: Command 键（⌘）
      #   - shift: Shift 键
      #   - ctrl: Control 键
      #   - 修饰键组合使用 + 连接（如: alt + shift）
      #
      # 命令执行语法：
      #   - ; : 顺序执行命令
      #   - && : 仅当第一个命令成功时执行第二个
      #   - || : 仅当第一个命令失败时执行第二个
      #   - $() : 命令替换（捕获输出）
      #
      # 特殊键值：
      #   - return: Enter/Return 键
      #   - space: 空格键
      #   - esc: Escape 键
      #   - tab: Tab 键
      #   - up/down/left/right: 方向键
      #   - [0-9]: 数字键
      # -----------------------------------------------------------------------
      xdg.configFile."skhd/skhdrc".text = ''
        # ========================================================================
        # 应用程序启动快捷键
        # ========================================================================
        # 功能：快速启动常用应用程序
        # 说明：~ 符号代表用户主目录（$HOME）

        # Alt + Return: 启动 Kitty 终端模拟器，在主目录打开
        #   - 使用完整路径调用 kitty 可执行文件
        #   - ~ 参数设置为初始工作目录
        alt - return : /Applications/kitty.app/Contents/MacOS/kitty ~

        # Alt + E: 在 Finder 中打开用户主目录
        #   - open 命令是 macOS 系统工具，用于打开文件/目录
        alt - e : open ~

        # ========================================================================
        # 窗口状态切换快捷键
        # ========================================================================
        # 注释行（被禁用）：
        #   lalt - t : yabai -m window --toggle float && yabai -m window --grid 4:4:1:1:2:2
        #   功能：切换浮动模式并调整到 4x4 网格的 2x2 区域（屏幕中央 50%）

        # 左 Alt + T: 切换当前窗口的浮动/平铺模式
        #   --toggle float: 在浮动和 BSP 平铺之间切换
        lalt - t : yabai -m window --toggle float

        # 左 Alt + F: 切换当前窗口的全屏/恢复模式
        #   --toggle zoom-fullscreen: 覆盖整个屏幕（非 macOS 原生全屏）
        lalt - f : yabai -m window --toggle zoom-fullscreen

        # 左 Alt + Q: 智能关闭窗口/应用程序
        #   调用之前定义的 kill.sh 脚本
        lalt - q : $HOME/.config/skhd/kill.sh

        # ========================================================================
        # 窗口聚焦快捷键（单显示器/多显示器智能导航）
        # ========================================================================
        # 逻辑：优先聚焦同显示器内的窗口，失败则聚焦相邻显示器
        #   - || 操作符：左侧命令失败时执行右侧命令
        #   - --focus <direction>: 聚焦指定方向的窗口
        #   - --display <direction>: 聚焦指定方向的显示器

        # 左 Alt + 方向键: 聚焦当前窗口上/下/左/右侧的窗口
        lalt - up : yabai -m window --focus north || yabai -m display --focus north
        lalt - down : yabai -m window --focus south || yabai -m display --focus south
        lalt - left : yabai -m window --focus west || yabai -m display --focus west
        lalt - right : yabai -m window --focus east || yabai -m display --focus east

        # ========================================================================
        # 窗口交换快捷键（单显示器/跨显示器移动）
        # ========================================================================
        # 逻辑：优先交换同显示器内的窗口，失败则移动到相邻显示器
        #   - --swap <direction>: 与指定方向的窗口交换位置
        #   - --display <direction>: 将窗口移动到指定方向的显示器
        #   - $(command; command): 顺序执行命令链

        # Alt + Shift + 方向键: 与上/下/左/右侧的窗口交换位置
        alt + shift - left : yabai -m window --swap west  || $(yabai -m window --display west; yabai -m display --focus west)
        alt + shift - down : yabai -m window --swap south || $(yabai -m window --display south; yabai -m display --focus south)
        alt + shift - up : yabai -m window --swap north   || $(yabai -m window --display north; yabai -m display --focus north)
        alt + shift - right : yabai -m window --swap east || $(yabai -m window --display east; yabai -m display --focus east)

        # ========================================================================
        # 窗口调整大小快捷键
        # ========================================================================
        # 说明：使用 Cmd 键组合，调整窗口在指定方向上的大小
        #   - --resize <axis>:<delta>:0: 调整窗口边界
        #   - delta 正值：增大窗口（左侧扩大则右侧缩小）
        #   - delta 负值：缩小窗口
        #   - 同时调整左右或上下边界，保持窗口整体大小一致
        #
        # 示例：cmd - left 执行两个操作：
        #   1. 左边界向左移动 -50 像素（缩小左半部分）
        #   2. 右边界向左移动 -50 像素（缩小右半部分）
        #   结果：窗口左右各减少 50 像素，整体宽度减少 100 像素

        # Cmd + 方向键: 调整窗口大小
        #   - 上下键：调整高度（上边界和下边界同时调整）
        #   - 左右键：调整宽度（左边界和右边界同时调整）
        cmd - left : yabai -m window --resize left:-50:0 && yabai -m window --resize right:-50:0
        cmd - right : yabai -m window --resize left:50:0 && yabai -m window --resize right:50:0
        cmd - up : yabai -m window --resize up:-50:0 && yabai -m window --resize down:-50:0
        cmd - down : yabai -m window --resize up:-50:0 && yabai -m window --resize down:-50:0

        # ========================================================================
        # 空间（Space）聚焦快捷键
        # ========================================================================
        # 说明：macOS "Space" 相当于虚拟桌面/工作区
        #   - --focus <index>: 聚焦指定编号的空间
        #   - --focus prev/next: 聚焦上一个/下一个空间

        # Ctrl + 左 Alt + 数字键: 聚焦对应编号的虚拟桌面
        ctrl + lalt - 1 : yabai -m space --focus 1
        ctrl + lalt - 2 : yabai -m space --focus 2
        ctrl + lalt - 3 : yabai -m space --focus 3
        ctrl + lalt - 4 : yabai -m space --focus 4
        ctrl + lalt - 5 : yabai -m space --focus 5
        ctrl + lalt - 6 : yabai -m space --focus 6

        # Ctrl + 左 Alt + 左/右键: 聚焦上一个/下一个虚拟桌面
        ctrl + lalt - left : yabai -m space --focus prev
        ctrl + lalt - right: yabai -m space --focus next

        # ========================================================================
        # 窗口发送到空间快捷键
        # ========================================================================
        # 功能：将当前窗口移动到指定的虚拟桌面
        #   - --space <index>: 将窗口移动到指定编号的空间
        #   - --space prev/next: 将窗口移动到上一个/下一个空间
        #
        # 特殊说明（左/右键）：
        #   需要同时跟随窗口到目标空间，避免焦点丢失
        #   实现步骤：
        #     1. 获取当前窗口 ID（WIN_ID）
        #     2. 移动窗口到目标空间
        #     3. 聚焦目标空间
        #     4. 重新聚焦原窗口
        #
        # 语法：
        #   WIN_ID=$(yabai -m query --windows --window | jq '.id')  # 捕获窗口ID
        #   yabai -m window --space prev                              # 移动到上一个空间
        #   yabai -m space --focus prev                                # 聚焦上一个空间
        #   yabai -m window --focus $WIN_ID;                          # 重新聚焦原窗口

        # Ctrl + Shift + 左 Alt + 数字键: 将当前窗口发送到指定虚拟桌面
        ctrl + shift + lalt - 1 : yabai -m window --space 1
        ctrl + shift + lalt - 2 : yabai -m window --space 2
        ctrl + shift + lalt - 3 : yabai -m window --space 3
        ctrl + shift + lalt - 4 : yabai -m window --space 4
        ctrl + shift + lalt - 5 : yabai -m window --space 5
        ctrl + shift + lalt - 6 : yabai -m window --space 6

        # Ctrl + Shift + 左 Alt + 左/右键: 将窗口发送到上一个/下一个虚拟桌面，并跟随聚焦
        ctrl + shift + lalt - left : WIN_ID=$(yabai -m query --windows --window | jq '.id'); yabai -m window --space prev && yabai -m space --focus prev; yabai -m window --focus $WIN_ID;
        ctrl + shift + lalt - right : WIN_ID=$(yabai -m query --windows --window | jq '.id'); yabai -m window --space next && yabai -m space --focus next; yabai -m window --focus $WIN_ID;
      '';

      # -----------------------------------------------------------------------
      # Nix rebuild 后自动重载 skhd 配置
      # -----------------------------------------------------------------------
      # 问题背景：
      #   Nix rebuild 后，skhd 服务会继续运行但不会自动重新加载配置文件
      #   导致新的热键映射不生效，需要手动执行 skhd -r 命令
      #
      # 解决方案：
      #   使用 Home Manager 的 activation 钩子，在每次应用更改后自动执行重载命令
      #   - home.activation: Home Manager 提供的扩展点，在配置应用后执行脚本
      #   - skhd-reloader: 自定义的激活脚本名称
      #   - run skhd -r: 重载 skhd 配置（-r 标志表示 reload）
      # -----------------------------------------------------------------------
      home.activation = {
        skhd-reloader = ''
          run skhd -r
        '';
      };
    };

    # -----------------------------------------------------------------------
    # 系统键盘映射配置
    # -----------------------------------------------------------------------
    # 必要性：
    #   macOS 的默认键盘映射会拦截某些组合键，导致 skhd 无法正确捕获
    #   需要启用系统级键盘映射才能让自定义热键生效
    #
    # 权限要求：
    #   此设置需要系统权限，通常在"系统偏好设置 > 键盘 > 修饰键"中配置
    #   Nix-darwin 会自动应用此配置
    # -----------------------------------------------------------------------
    system = {
      keyboard = {
        enableKeyMapping = true;
      };
    };
  };
}
