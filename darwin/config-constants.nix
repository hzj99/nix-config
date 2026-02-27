# ==============================================================================
# Nix-Darwin 配置常量定义 (Configuration Constants)
# ==============================================================================
#
# 功能说明：
#   定义所有 Nix 配置中使用的魔法数字和硬编码值，提高可维护性。
#
# 设计原则：
#   - 集中管理：统一修改所有常量值
#   - 语义化命名：使用描述性名称替代魔法数字
#   - 分组管理：按功能模块分组常量定义
#
# 使用方法：
#   在 Nix 配置文件中导入此模块：
#     { pkgs, vars, configConstants, ... }:
#     system.defaults.NSGlobalDomain.KeyRepeat = configConstants.keyboard.fastest;
#
# ==============================================================================

{
  # ==============================================================================
  # 键盘设置常量
  # ==============================================================================
  keyboard = {
    # KeyRepeat: 键盘重复延迟（毫秒）
    #   fastest:   1 毫秒（最快速响应）
    #   default:   6 毫秒（默认延迟）
    #   slowest: 120 毫秒（最长延迟）
    fastest = 1;
    default = 6;
    slowest = 120;

    # KeyRepeatInterval: 键盘重复间隔（毫秒）
    intervalFast = 10;
    intervalDefault = 30;
    intervalSlow = 60;
  };

  # ==============================================================================
  # Dock 设置常量
  # ==============================================================================
  dock = {
    # tilesize: Dock 图标大小（像素）
    small = 16;
    default = 48;
    large = 64;

    # autohide-delay: Dock 延迟显示时间（秒）
    noDelay = 0;
    shortDelay = 0.2;
    mediumDelay = 0.5;
    longDelay = 1.0;

    # autohide-time-modifier: Dock 动画时间（秒）
    instant = 0;
    fast = 0.1;
    default = 0.2;
    slow = 0.5;
  };

  # ==============================================================================
  # 窗口管理常量
  # ==============================================================================
  window = {
    # window_gap: 窗口间距（像素）
    narrowGap = 4;
    defaultGap = 10;
    wideGap = 16;
    extraWideGap = 24;

    # split_ratio: 窗口分割比例（0.0 - 1.0）
    equalSplit = 0.50;
    favorNew = 0.30;
    favorOld = 0.70;
    quarter = 0.25;
    threeQuarters = 0.75;

    # window_border_width: 窗口边框宽度（像素）
    thin = 1;
    default = 2;
    thick = 3;
    extraThick = 4;

    # window_padding: 窗口与屏幕边缘间距（像素）
    noPadding = 0;
    smallPadding = 8;
    defaultPadding = 10;
    largePadding = 16;
  };

  # ==============================================================================
  # 颜色常量（ARGB 格式）
  # ==============================================================================
  colors = {
    # 透明度级别
    alpha = {
      fullyTransparent = "0x00";
      mostlyTransparent = "0x40";
      halfTransparent = "0x80";
      mostlyOpaque = "0xc0";
      fullyOpaque = "0xff";
    };

    # 灰度色系（AARRGGBB）
    gray = {
      light = "0xffd9d9d9";
      medium = "0xffa6a6a6";
      dark = "0xff737373";
    };

    # 品牌色（AARRGGBB）
    brand = {
      blue = "0xff007aff";
      green = "0xff34c759";
      orange = "0xffff9500";
      purple = "0xffaf52de";
      red = "0xffff3b30";
      yellow = "0xffffcc00";
    };
  };
}
