# ==============================================================================
# Nix-Darwin 主机配置入口
# ==============================================================================
#
# 功能说明：
#   定义多台 macOS 主机的配置模板，使用 mkHost 函数统一管理。
#   每个主机配置包含系统架构、模块导入和主机特定变量。
#
# 主机列表：
#   - MacBookIntel: MacBook8,1 (2015, Intel Core M, x86_64)
#   - MacBookAirM1: MacBookAir10,1 (2020, Apple M1, aarch64)
#   - MacBookAirM3: MacBookAir15,12 (2024, Apple M3, aarch64, 工作机)
#
# 配置架构：
#   1. mkHost 函数：生成 darwinSystem 配置
#   2. 基础模块：所有主机共用的模块（Home Manager、Nixvim 等）
#   3. 额外模块：主机特定模块（intel.nix、m1.nix、work.nix）
#   4. 特殊参数：传递 inputs、system、vars 等变量到模块
#
# 使用方法：
#   在 flake.nix 中引用主机配置：
#     darwinConfigurations.MacBookIntel = darwin.MacBookIntel;
#
# 构建命令：
#   nix run .#darwin-rebuild -- switch --flake .#MacBookIntel
# ==============================================================================

{ inputs, overlays, vars, ... }:

# ==============================================================================
# mkHost 主机配置生成函数
# ==============================================================================
# 功能：根据参数生成 Nix-darwin 主机配置
#
# 参数说明：
#   - name: 主机名称（字符串，如 "MacBookIntel"）
#       用途：识别主机，传递到 vars.hostName
#       示例："MacBookIntel"
#
#   - system: 系统架构（字符串）
#       可选值：
#         - "x86_64-darwin": Intel/AMD Mac
#         - "aarch64-darwin": Apple Silicon (M1/M2/M3)
#       影响：nixpkgs 平台选择
#
#   - extraModules: 额外模块列表（列表，默认为 [ ]）
#       用途：添加主机特定配置
#       示例：[ ./intel.nix, ./modules/kitty.nix ]
#       合并方式：与基础模块列表拼接 (++)
#
#   - hostVars: 主机特定变量（属性集，默认为 { }）
#       用途：覆盖默认 vars 变量
#       合并方式：vars // hostVars（hostVars 覆盖 vars）
#       示例：{ user = "lucp10771" }
#
#   - description: 主机描述（字符串，默认为 "Default Config"）
#       用途：文档说明，不影响配置
#       示例："MacBook8,1 'Core M' 1.2 12 inch (2015) A1534"
#
# 返回值：
#   - darwinSystem 配置属性集（Nix-darwin 主机配置对象）
#       包含：模块列表、特殊参数、系统架构等
#
# 函数逻辑：
#   1. 调用 inputs.darwin.lib.darwinSystem 生成配置
#   2. 继承 system 参数（系统架构）
#   3. 设置 specialArgs：
#      - inputs: flake 输入（nixpkgs、home-manager 等）
#      - system: 系统架构
#      - vars: 合并后的变量（vars // { hostName = name; } // hostVars）
#   4. 构建模块列表：
#      - 基础模块：nixpkgs overlays、allowUnfree、Home Manager、mac-app-util、Nixvim
#      - 额外模块：extraModules 参数传入的模块
# ==============================================================================
let
  mkHost = { name, system, extraModules ? [ ], hostVars ? { }, description ? "Default Config" }:
    inputs.darwin.lib.darwinSystem {
      # 继承 system 参数（系统架构）
      inherit system;

      # 设置特殊参数（传递到所有模块）
      specialArgs = {
        # 传递 flake 输入（nixpkgs、home-manager 等）
        inherit inputs system;

        # 合并变量：
        #   1. vars: 全局变量（来自 flake.nix）
        #   2. { hostName = name; }: 添加主机名称
        #   3. hostVars: 主机特定变量（覆盖前面的值）
        #   合并顺序：vars -> { hostName } -> hostVars（后者覆盖前者）
        vars = vars // { hostName = name; } // hostVars;
      };

      # 构建模块列表
      #   格式：[ 基础模块 ] ++ extraModules
      #   基础模块：
      #     1. nixpkgs 配置（overlays、allowUnfree）
      #     2. Home Manager 集成
      #     3. mac-app-util（macOS 应用管理工具）
      #     4. Nixvim（Neovim 配置框架）
      modules =
        [
          # Nixpkgs 配置
          {
            # 应用自定义 overlays（包覆盖和添加）
            nixpkgs.overlays = overlays;

            # 允许非自由软件包
            #   功能：允许安装闭源软件（VS Code、Chrome 等）
            #   默认值：false（仅允许自由软件）
            #   示例：unfreePkgs = [ "vscode" "google-chrome" ]
            nixpkgs.config.allowUnfree = true;
          }

          # Home Manager Darwin 模块
          #   功能：在 Nix-darwin 中集成 Home Manager
          #   配置：
          #     - useGlobalPkgs: 使用全局 nixpkgs（节省磁盘空间）
          #     - useUserPackages: 安装到用户 profile（/etc/profiles/per-user）
          #     - sharedModules: 共享模块（mac-app-util）
          inputs.home-manager.darwinModules.home-manager
          {
            # 使用全局 nixpkgs（与 Nix-darwin 共享）
            #   优点：避免重复下载，节省磁盘空间
            #   缺点：无法为不同用户使用不同 nixpkgs 版本
            home-manager.useGlobalPkgs = true;

            # 安装到用户 profile（而非系统 profile）
            #   路径：/etc/profiles/per-user/<username>/
            #   优点：用户可独立管理包，无需 root 权限
            home-manager.useUserPackages = true;

            # 共享 Home Manager 模块
            #   功能：传递模块到所有用户配置
            #   当前模块：mac-app-util（管理 macOS 应用）
            home-manager.sharedModules = [
              inputs.mac-app-util.homeManagerModules.default
            ];
          }

          # mac-app-util Darwin 模块
          #   功能：集成 macOS 应用管理（Dock、Spotlight 等）
          inputs.mac-app-util.darwinModules.default

          # Nixvim Darwin 模块
          #   功能：集成 Neovim 配置（Vim 插件、配置文件）
          inputs.nixvim.nixDarwinModules.nixvim
        ]
        # 拼接额外模块（主机特定配置）
        ++ extraModules;
    };
in
# ==============================================================================
# 主机配置列表
# ==============================================================================
# 说明：每台 Mac 的特定配置
#   - name: 主机名称（flake 引用名称）
#   - description: 硬件规格描述
#   - system: 系统架构（影响 nixpkgs 平台）
#   - extraModules: 主机特定模块（intel.nix、m1.nix、work.nix）
#   - hostVars: 主机特定变量（覆盖默认 vars）
# ==============================================================================
{
  # -------------------------------------------------------------------------
  # MacBook Intel (2015, Core M)
  # -------------------------------------------------------------------------
  MacBookIntel = mkHost {
    description = "MacBook8,1 'Core M' 1.2 12 inch (2015) A1534";
    name = "MacBookIntel";
    system = "x86_64-darwin";

    # 额外模块：
    #   - ./intel.nix: Intel 特定配置（系统默认值、Homebrew 应用）
    #   - ./modules/kitty.nix: Kitty 终端模拟器配置
    #   - ./modules/zsh.nix: Zsh Shell 配置
    extraModules = [
      ./intel.nix
      ./modules/kitty.nix
      ./modules/zsh.nix
    ];
  };

  # -------------------------------------------------------------------------
  # MacBook Air M1 (2020, Apple Silicon)
  # -------------------------------------------------------------------------
  MacBookAirM1 = mkHost {
    description = "MacBookAir10,1 M1 13 inch (2020)";
    name = "MacBookAirM1";
    system = "aarch64-darwin";

    # 额外模块：
    #   - ./darwin-configuration.nix: 主系统配置（通用配置）
    #   - ./m1.nix: M1 特定配置（Hyprspace、Homebrew 应用）
    extraModules = [
      ./darwin-configuration.nix
      ./m1.nix
    ];
  };

  # -------------------------------------------------------------------------
  # MacBook Air M3 (2024, 工作机)
  # -------------------------------------------------------------------------
  MacBookAirM3 = mkHost {
    description = "Work MacBookAir15,12 M3 13 inch (2024)";
    name = "MacBookAirM3";
    system = "aarch64-darwin";

    # 额外模块：
    #   - ./work.nix: 工作环境特定配置（公司工具、开发者工具）
    extraModules = [
      ./work.nix
    ];

    # 主机特定变量：
    #   覆盖默认 vars.user（工作账户）
    #   影响：用户主目录、Home Manager 配置、Homebrew 安装路径
    hostVars = {
      user = "lucp10771";
    };
  };
}
