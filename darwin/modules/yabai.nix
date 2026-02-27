# ==============================================================================
# yabai - Tiling Window Manager for macOS
# ==============================================================================
#
# 版本: 1.2.0
# 最后更新: 2025-02-27
# 变更日志:
#   - v1.2.0 (2025-02-27): 使用配置常量替代魔法数字，增强错误处理
#   - v1.1.0 (2025-01-15): 添加 JankyBorders 集成
#   - v1.0.0 (2024-12-01): 初始版本
#
# ==============================================================================
#
# 功能说明：
#   yabai 是 macOS 平台的平铺式窗口管理器，类似于 Linux 上的 i3、awesome。
# 该模块配置了 yabai 服务，定义了窗口布局、边框样式和窗口管理规则。
#
# 技术特性：
#   - 基于 BSD 二进制接口的窗口注入技术（Scripting Addition）
#   - 支持 BSP（Binary Space Partitioning）平铺布局
#   - 实现窗口边框高亮（JankyBorders）增强视觉反馈
#   - 支持窗口规则配置，排除特殊应用程序（系统设置、计算器等）
#   - 集成 macOS Mission Control 空间（Space）管理
#
# 系统要求：
#   - macOS 10.15+ (Catalina 及以上版本)
#   - 必须禁用系统完整性保护（SIP）的某些组件：
#     1. 执行: sudo csrutil disable
#     2. 重启进入恢复模式
#     3. 执行: sudo nvram boot-args=-arm64e_preview_abi
#     4. 重启
#   - 在"系统偏好设置 > 安全性与隐私 > 隐私 > 辅助功能"中授权 yabai
#   - 在"系统偏好设置 > 安全性与隐私 > 隐私 > 磁盘访问"中授权 yabai
#
# 使用方法：
#   在主机配置文件中启用此模块：
#     yabai.enable = true;
#
# 注意事项：
#   - 与其他窗口管理器（Aerospace、Hyprspace）存在冲突，请勿同时启用
#   - 必须配合 skhd 热键守护进程使用（模块已自动启用）
#   - 启用 Scripting Addition 可能影响系统稳定性，建议仅在开发环境使用
#   - Nix rebuild 后需手动执行 yabai --restart-service 重载（已通过 activation 自动化）
#   - 窗口边框颜色使用 ARGB 格式（0xAARRGGBB），AA 为透明度
#
# ==============================================================================

{ config, lib, pkgs, vars, configConstants, ... }:

with lib;
{
  # ==============================================================================
  # 模块选项定义
  # ==============================================================================
  options.yabai = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = mdDoc ''
        Tiling Window Manager for MacOS

        启用 yabai 平铺式窗口管理器服务。

        类型：布尔值
        默认值：false（默认不启用）
        依赖：需要配合 skhd 热键守护进程使用

        系统要求：
          - 禁用 SIP 部分组件（参考文件头部的系统要求）
          - 授权辅助功能和磁盘访问权限
      '';
    };
  };

  # ==============================================================================
  # 配置实现（条件执行）
  # ==============================================================================
  config = mkIf config.yabai.enable {
    # ==============================================================================
    # 系统兼容性检查
    # ==============================================================================
    config.assertions = [
      {
        assertion = lib.versionAtLeast config.system.stateVersion "22.05";
        message = "yabai 模块需要 Nix-darwin 22.05 或更高版本。";
      }
    ];
    # ==============================================================================
    # 系统级服务配置
    # ==============================================================================
    services = {
      # -----------------------------------------------------------------------
      # yabai 主服务配置
      # -----------------------------------------------------------------------
      yabai = {
        enable = true;

        # 启用脚本注入（Scripting Addition）
        # 功能：允许 yabai 操作 macOS 窗口系统的底层 API
        #
        # 系统要求（已注释的命令）：
        #   1. csrutil disable：禁用 SIP 的部分组件
        #   2. sudo nvram boot-args=-arm64e_preview_abi：启用 ARM64 ABI 预览模式
        #
        # 风险提示：
        #   - 可能影响系统稳定性和安全性
        #   - 建议仅在开发环境启用，生产环境谨慎使用
        #   - 某些 macOS 更新可能重置此设置
        enableScriptingAddition = true;

        # 指定 yabai 包的来源（使用 nixpkgs 版本）
        package = pkgs.yabai;
      };

      # -----------------------------------------------------------------------
      # JankyBorders 窗口边框配置
      # -----------------------------------------------------------------------
      # 功能：为窗口添加圆角边框，增强视觉反馈和窗口识别
      #
      # 技术实现：
      #   - 基于 macOS 的 CGWindowListCopyWindowInfo API
      #   - 实时监听窗口创建/销毁/焦点变化事件
      #   - 使用 CALayer 绘制边框（硬件加速）
      #
      # 颜色格式：ARGB (0xAARRGGBB)
      #   - AA: Alpha 通道（透明度，0x00=完全透明，0xff=完全不透明）
      #   - RR: 红色分量
      #   - GG: 绿色分量
      #   - BB: 蓝色分量
      #
      # 当前配置：
      #   - 激活窗口：完全不透明的浅灰色（使用常量）
      #   - 非激活窗口：完全透明的浅灰色（即隐藏，使用常量）
      #   - 边框样式：圆角（round）
      #   - 边框宽度：5.0 像素
      jankyborders = {
        enable = true;
        active_color = "${configConstants.colors.alpha.fullyOpaque}${configConstants.colors.gray.medium}";
        inactive_color = "${configConstants.colors.alpha.fullyTransparent}${configConstants.colors.gray.medium}";
        style = "round";
        width = 5.0;
      };
    };

    # ==============================================================================
    # Homebrew Cask 安装
    # ==============================================================================
    # spaceid: 显示当前 Mission Control 空间编号的菜单栏工具
    #   - 功能：在菜单栏显示当前虚拟桌面的编号
    #   - 用途：配合 yabai 的空间管理快捷键使用，快速定位工作区
    #   - 替代方案：可使用 yabai 的 --focus 命令查询当前空间
    homebrew = {
      casks = [
        "spaceid"
      ];
    };

    # ==============================================================================
    # Home Manager 用户配置
    # ==============================================================================
    home-manager.users.${vars.user} = {
      # -----------------------------------------------------------------------
      # Nix rebuild 后自动重载 yabai 配置
      # -----------------------------------------------------------------------
      # 问题背景：
      #   Nix rebuild 后，yabai 服务会继续运行但不会自动重新加载配置文件
      #   特别是 Scripting Addition 需要重新加载（--load-sa）
      #
      # 解决方案：
      #   使用 Home Manager 的 activation 钩子，在每次应用更改后执行重载命令
      #   - home.activation: Home Manager 提供的扩展点，在配置应用后执行脚本
      #   - yabai-reloader: 自定义的激活脚本名称
      #
      # 执行步骤：
      #   1. run yabai --restart-service: 重启 yabai 服务（应用新配置）
      #   2. run sudo yabai --load-sa: 重新加载 Scripting Addition（需要 root 权限）
      #
      # 注意事项：
      #   --load-sa 命令需要 sudo 权限，建议将用户加入 wheel 组或配置 sudo 免密
      #   - 可通过 visudo 配置：username ALL=(ALL) NOPASSWD: /run/current-system/sw/bin/yabai --load-sa
      #   错误处理：如果命令失败，输出错误信息但继续执行（非关键错误）
      # -----------------------------------------------------------------------
      home.activation = {
        yabai-reloader = lib.hm.dag.entryAfter ["writeBoundary"] ''
          echo "正在重启 yabai 服务..." >&2
          if ! run yabai --restart-service 2>&1; then
            echo "警告：重启 yabai 服务失败" >&2
          fi

          echo "正在加载 yabai Scripting Addition..." >&2
          if ! run sudo yabai --load-sa 2>&1; then
            echo "错误：加载 Scripting Addition 失败。请确保已禁用 SIP。" >&2
            exit 1
          fi
        '';
      };

      # -----------------------------------------------------------------------
      # yabai 主配置文件（yabairc）
      # -----------------------------------------------------------------------
      # 语法规范：
      #   yabai -m config <key> <value>
      #   yabai -m rule --add <condition> <action>
      #
      # 配置分类：
      #   1. 全局配置：auto_balance, padding, layout 等
      #   2. 布局配置：split_ratio, window_placement 等
      #   3. 外观配置：window_border, window_gap 等
      #   4. 规则配置：排除特定应用程序的管理
      # -----------------------------------------------------------------------
      xdg.configFile."yabai/yabairc".text = ''
        # ========================================================================
        # 启动配置
        # ========================================================================
        # 重新加载 Scripting Addition
        #   - 必须在 yabai 启动时加载，否则无法操作窗口系统
        #   - 需要 sudo 权限（通过 yabai-reloader 脚本执行）
        sudo yabai --load-sa

        # ========================================================================
        # 全局布局配置
        # ========================================================================
        # 关闭自动平衡
        #   功能：禁用窗口自动平衡，避免窗口大小被意外调整
        #   原理：yabai 默认会在窗口添加/删除时重新平衡布局
        #   效果：窗口大小保持稳定，由用户手动调整
        yabai -m config auto_balance off

        # 设置窗口间距（Padding）
        #   说明：窗口与屏幕边缘的距离，单位：像素
        #   - 使用常量：configConstants.window.defaultPadding
        yabai -m config bottom_padding ${toString configConstants.window.defaultPadding}
        yabai -m config left_padding ${toString configConstants.window.defaultPadding}
        yabai -m config right_padding ${toString configConstants.window.defaultPadding}
        yabai -m config top_padding ${toString configConstants.window.defaultPadding}

        # 设置窗口布局算法
        #   bsp (Binary Space Partitioning): 二进制空间分割
        #     - 将屏幕递归分割为二叉树结构
        #     - 每个节点代表一个容器，叶子节点是窗口
        #     - 支持水平和垂直分割（split_ratio 控制比例）
        #   其他可用布局：
        #     - stack: 堆叠布局（类似 iTerm2）
        #     - float: 浮动布局（默认 macOS 行为）
        yabai -m config layout bsp

        # ========================================================================
        # 鼠标行为配置
        # ========================================================================
        # 禁用鼠标跟随焦点
        #   功能：鼠标移动不改变窗口焦点
        #   优点：避免意外激活窗口，提高操作精确性
        #   缺点：需要使用点击或快捷键激活窗口
        yabai -m config mouse_follows_focus off

        # ========================================================================
        # 窗口分割配置
        # ========================================================================
        # 设置分割比例
        #   说明：窗口分割时的大小比例（0.0 - 1.0）
        #   - 使用常量：configConstants.window.equalSplit
        #   影响：所有手动分割（水平/垂直）和自动分割操作
        yabai -m config split_ratio ${configConstants.window.equalSplit}

        # ========================================================================
        # 窗口外观配置
        # ========================================================================
        # 启用窗口边框
        #   功能：为窗口添加边框，增强视觉反馈
        #   替代方案：可使用 JankyBorders 实现更丰富的边框效果
        yabai -m config window_border on

        # 设置窗口边框宽度
        #   单位：像素
        #   - 使用常量：configConstants.window.default
        yabai -m config window_border_width ${toString configConstants.window.default}

        # 设置窗口间隙
        #   说明：相邻窗口之间的间距，单位：像素
        #   - 使用常量：configConstants.window.defaultGap
        yabai -m config window_gap ${toString configConstants.window.defaultGap}

        # ========================================================================
        # 窗口放置策略
        # ========================================================================
        # 设置窗口放置策略
        #   first_child: 新窗口作为第一个子节点（占据容器左侧/上侧）
        #   second_child: 新窗口作为第二个子节点（占据容器右侧/下侧）
        #   影响：新窗口创建时的默认位置
        #
        # 示例（水平分割）：
        #   - first_child: [新窗口] | [旧窗口]
        #   - second_child: [旧窗口] | [新窗口]
        yabai -m config window_placement second_child

        # ========================================================================
        # 窗口管理规则（排除特定应用程序）
        # ========================================================================
        # 语法：yabai -m rule --add <condition> <action>
        # 条件匹配：支持正则表达式
        #   - app="^appName$": 完全匹配应用程序名称
        #   - title='^pattern$': 匹配窗口标题
        # 动作：
        #   - manage=off: 不管理此窗口（浮动、不受 yabai 控制）
        #   - manage=on: 管理此窗口（默认行为）
        #   - grid=x:y:u:v:w:h: 设置网格布局
        #
        # 排除原因：
        #   1. 系统应用：System Settings、Activity Monitor 等需要原生行为
        #   2. 临时窗口："Opening" 窗口、通知弹窗等
        #   3. 特殊应用：App Store、Disk Utility 等有自己的窗口管理逻辑
        #   4. 工具应用：Weather、Calculator 等通常是浮动小窗口

        # 排除标题为 "Opening" 的窗口（如浏览器下载窗口）
        yabai -m rule --add title='^(Opening)' manage=off

        # 排除系统应用程序
        yabai -m rule --add app="^System Settings$" manage=off
        yabai -m rule --add app="^Calculator$" manage=off
        yabai -m rule --add app="^App Store$" manage=off
        yabai -m rule --add app="^Disk Utility$" manage=off
        yabai -m rule --add app="^Calendar$" manage=off
        yabai -m rule --add app="^Activity Monitor$" manage=off
        yabai -m rule --add app="^Weather$" manage=off

        # Finder 排除（已注释，如需启用请取消注释）
        # 原因：Finder 是 macOS 核心文件管理器，管理可能导致系统不稳定
        # yabai -m rule --add app="^Finder$" manage=off

        # 排除第三方应用程序
        yabai -m rule --add app="^Garmin Express$" manage=off
        yabai -m rule --add app="^Creative Cloud$" manage=off
      '';
    };
  };
}
