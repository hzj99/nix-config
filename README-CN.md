# NixOS 与 Nix-Darwin 系统配置 Flake

**作者**: Matthias Benaets  
**描述**: 关于本 flake 的一般信息及其安装配置方法

---

## 目录

- [系统组件](#系统组件)
- [NixOS 安装指南](#nixos-安装指南)
- [Nix 安装指南](#nix-安装指南)
- [Nix-Darwin 安装指南](#nix-darwin-安装指南)
- [指南](#指南)
- [常见问题](#常见问题)

---

## 系统组件

| 组件         | NixOS - Wayland | NixOS - Wayland/Xorg | NixOS - Xorg    | Darwin                 |
|--------------|-----------------|----------------------|-----------------|------------------------|
| 显示管理器   | /               | GDM                  | LightDM         | /                      |
| 窗口管理器/桌面环境 | Hyprland        | Gnome                | Bspwm           | HyprSpace              |
| 合成器       | Hyprland        | Mutter               | Picom (jonaburg)| /                      |
| 状态栏       | Noctalia        | /                    | Polybar         | /                      |
| 快捷键       | Hyprland        | /                    | Sxhkd           | Raycast                |
| 启动器       | Noctalia        | Gnome                | Rofi            | Raycast                |
| GTK 主题     | Seti            | Adwaita              | Orchis-Dark     | /                      |
| 通知系统     | Noctalia        | Gnome                | Dunst           | /                      |
| 终端模拟器   | Kitty           | Kitty                | Kitty           | Kitty                  |
| 使用主机     | Beelink         | Work                 | VM              | MacBook {Intel, AirM1, AirM3} |

### 其他配置

本 flake 还包含其他桌面环境/窗口管理器配置(参见 "NixOS - Other")。只需在 `./hosts/<host>/default` 和 `home.nix` 中链接到正确的 `default/home.nix` 即可。

此外还有一个主机名为 `pacman` 的通用 Nix 配置,可用于几乎任何 Linux 发行版。

### 所有主机通用组件

| 组件      | 工具      |
|-----------|-----------|
| Shell     | Zsh       |
| 终端      | Kitty     |
| 编辑器    | Neovim    |

---

## NixOS 安装指南

本 flake 目前包含 **3** 个主机配置:

1. **Beelink**
   - UEFI 启动,使用 systemd-boot
2. **Work**
   - UEFI 启动,使用 GRUB
3. **VM**
   - 传统(Legacy)启动,使用 GRUB

### 构建 Flakes

可以使用以下命令构建 flake:

```bash
$ sudo nixos-rebuild switch --flake <path>#<hostname>
```

示例:

```bash
$ sudo nixos-rebuild switch --flake .#desktop
```

### 磁盘分区

分区方案取决于选择的主机类型。

#### UEFI 分区

**命令说明:**

- **分区标签:**
  - Boot = "boot"
  - Home = "nixos"
- **分区大小:**
  - Boot = 512MiB
  - Swap = 8GiB
  - Home = 剩余空间
- **无 Swap 配置:** 忽略第 3 行和第 7 行

```bash
# parted /dev/sda -- mklabel gpt
# parted /dev/sda -- mkpart primary 512MiB -8GiB
# parted /dev/sda -- mkpart primary linux-swap -8GiB 100%
# parted /dev/sda -- mkpart ESP fat32 1MiB 512MiB
# parted /dev/sda -- set 3 esp
# mkfs.ext4 -L nixos /dev/sda1
# mkswap -L /dev/sda2
# mkfs.fat -F 32 -n boot /dev/sda3
```

#### 传统(Legacy)分区

**命令说明:**

- **分区标签:**
  - Home & Boot = "nixos"
  - Swap = "swap"
- **分区大小:**
  - Swap = 8GiB
  - Home = 剩余空间
- **无 Swap 配置:** 忽略第 3 行和第 5 行

```bash
# parted /dev/sda -- mklabel msdos
# parted /dev/sda -- mkpart primary 1MiB -8GiB
# parted /dev/sda -- mkpart primary linux-swap -8GiB 100%
# mkfs.ext4 -L nixos /dev/sda1
# mkswap -L /dev/sda2
```

### 安装流程

#### UEFI 挂载

**命令说明:**

- 按标签挂载分区:
  - "nixos" → `/mnt`
  - "boot" → `/mnt/boot`

```bash
# mount /dev/disk/by-label/nixos /mnt
# mkdir -p /mnt/boot
# mount /dev/disk/by-label/boot /mnt/boot
```

#### 传统(Legacy)挂载

```bash
# mount /dev/disk/by-label/nixos /mnt
```

#### 额外挂载

**命令说明:**

- 挂载点: `/mnt/ssd`
- 存储设备标签: `ssd2`
- 如果存储设备没有标签:
  - 使用 `mount /dev/disk/by-uuid/ssd2 /mnt/ssd`

```bash
# mkdir -p /mnt/ssd
# mount /dev/disk/by-label/ssd2 /mnt/ssd
```

#### 生成配置

**命令说明:**

- 启用 Swap:
  - 如果没有配置 Swap 或内存足够,可忽略此步骤
- 配置文件生成位置: `/mnt/etc/nixos`
  - 如果是原作者,无需执行此步骤。硬件配置文件 `hardware-configuration.nix` 已包含在 flake 中
- 克隆仓库

```bash
# swapon /dev/sda2
# nixos-generate-config --root /mnt
# nix-env -iA nixos.git
# git clone https://github.com/matthiasbenaets/nixos-config /mnt/etc/nixos/<name>

# 可选步骤(非原作者)
# cp /mnt/etc/nixos/hardware-configuration.nix /mnt/etc/nixos/nixos-config/hosts/<host>/.
```

#### 可能的额外步骤

1. 将特定主机的 `hardware-configuration.nix` 替换为生成的 `/mnt/etc/nixos/hardware-configuration.nix`
2. 将现有网卡名称更改为系统中的实际名称
   - 查看生成的 `hardware-configuration.nix`
   - 或运行 `$ ip a` 命令
3. 在 `flake.nix` 中更改用户名
4. 设置 `users.users.${user}.initialPassword = ...`
   - 不推荐此方式。建议按照最后步骤设置
5. 如果计划使用 Doom Emacs 替代配置 `home.nix`,不要忘记在初始安装后的重建操作中链接到此 Nix 文件
   - 这是因为此配置使用了 `userActivationScript`,会在重建过程中超时
   - 如果 `$HOME/.emacs.d` 不存在,将自动安装
     - 如果此目录已存在,请移动或删除它

#### 执行安装

**命令说明:**

- 进入克隆的仓库目录
  - 本示例中为 `/mnt/etc/nixos/<name>`
- 可用主机:
  - desktop
  - laptop
  - vm

```bash
# cd /mnt/etc/nixos/<name>
# nixos-install --flake .#<host>
```

### 安装完成

1. 安装完成后设置 root 密码
2. 不使用 Live CD 重启系统
3. 登录系统
   1. 如果未设置 `initialPassword`,使用 TTY:
      - `Ctrl - Alt - F1`
      - 以 root 身份登录
      - `# passwd <user>`
      - `Ctrl - Alt - F7`
      - 以用户身份登录
4. 可选操作:
   - `$ sudo mv <克隆目录位置> <首选位置>`
   - `$ sudo chown -R <user>:users <新目录位置>`
   - `$ sudo rm /etc/nixos/configuration.nix` - 删除此文件是因为过去如果配置中包含自动更新,系统会自动更新此配置
   - 或再次克隆 flake 并应用相同更改
5. 双系统配置:
   - OSProber 首次安装后可能未找到 Windows 分区
   - 在执行以下命令后有很大概率可以找到:
     - `$ sudo nixos-rebuild switch --flake <配置路径>#<主机名>`
6. 系统重建:
   - `$ sudo nixos-rebuild switch --flake <配置路径>#<主机名>`
   - 例如: `$ sudo nixos-rebuild switch --flake ~/.setup#matthias`

---

## Nix 安装指南

本 flake 目前包含 **1** 个主机配置:

1. **pacman**

Linux 发行版必须已安装 Nix 包管理器。

```bash
$ sh <(curl -L https://nixos.org/nix/install) --daemon
```

为了在非 NixOS 系统上使用 Nix 包管理器时实现简单且可复现的配置,home-manager 是一个极佳的工具。本 flake 就是采用这种方式配置的。

### 安装流程

#### 初始安装

**命令说明:**

- 安装 git
- 克隆仓库
- 首次构建 flake
  - 这样做是为了使 home-manager 命令加入 PATH

```bash
$ nix-env -iA nixpkgs.git
$ git clone https://github.com/matthiasbenaets/nixos-config ~/.setup
$ cd ~/.setup
$ nix build --extra-experimental-features 'nix-command flakes' .#homeConfigurations.<host>.activationPackage
$ ./result/activate
```

#### 重建系统

由于 home-manager 现在已成为有效命令,可以使用以下命令重建系统。本示例从 flake 目录内部构建:

```bash
$ home-manager switch --flake <配置路径>#<主机名>
```

此命令将重建配置并自动激活。

### 配置完成

*大部分为可选操作或默认已正确配置*

1. NixGL 默认已配置,因此如果计划使用 OpenGL 或 Vulkan 的 GUI 应用程序:
   - `$ nixGLIntel <软件包>`
   - 或将其添加到别名文件中
2. 每次重建时,激活脚本会运行以将应用程序添加到系统菜单
   - 这基本上等同于将路径添加到 `XDG_DATA_DIRS`
   - 如果不希望这样做或位置不同,请更改此配置

---

## Nix-Darwin 安装指南

本 flake 目前包含 **1** 个主机配置:

1. **macbook**

Apple 计算机必须已安装 Nix 包管理器。

在终端中运行命令:

```bash
$ sh <(curl -L https://nixos.org/nix/install)
```

### 初始设置

**命令说明:**

- 创建 nix 配置目录
- 启用实验性功能以使用 flake

```bash
$ mkdir ~/.config/nix
$ echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
```

### 安装流程

#### 初始安装

**命令说明:**

- 安装 git
- 克隆仓库
- 在 Darwin 上首次构建 flake
  - 这样做是因为此时 darwin 命令尚不可用

```bash
$ nix-env -iA nixpkgs.git
$ git clone https://github.com/matthiasbenaets/nixos-config ~/.setup
$ cd ~/.setup
$ nix build .#darwinConfigurations.<host>.system
$ ./result/sw/bin/darwin-rebuild switch --flake .#<host>
```

`./result` 的位置取决于构建系统的位置。

#### 重建系统

由于 darwin 命令已添加到 PATH,可以从系统中的任何位置构建。本示例从 flake 目录内部重建:

```bash
$ darwin-rebuild switch --flake .#<host>
```

此命令将重建配置并自动激活。

### 配置完成

*大部分为可选操作或默认已正确配置*

1. 更改 Terminal 或 iTerm 的默认 Shell
   - `Terminal/iTerm > Preferences > General > Shells open with: Command > /bin/zsh`
2. 禁用安全键盘输入。Skhd 所需
   - `Terminal/iTerm > Secure Keyboard Entry`
3. 安装 XCode 以获取完整的开发环境
   - `$ xcode-select --install`

---

## 指南

- [NixOS 通用指南](./nixos.org)
- [其他 Linux 发行版上的 Nix](./nix.org)
- [MacOS 上使用 Nix-Darwin](./darwin.org)
- [贡献到 nixpkgs](./contrib.org)
- [使用 nix shells](./shell.org)

---

## 常见问题

### NixOS 是什么?

- NixOS 是基于 Nix 包管理器构建的 Linux 发行版
- 它使用声明式配置,支持可靠的系统升级

### Flake 是什么?

- Flakes 是 Nix 包管理器的即将推出的功能
- Flakes 允许以声明式方式指定主要代码依赖
- 它通过创建 `flake.lock` 文件实现这一点。主要代码依赖包括:
  - nixpkgs
  - home-manager

### Nix-Darwin 是什么?

- Nix-Darwin 是一种在 macOS 上使用 Darwin 基于 Unix 的核心组件集合来使用 Nix 模块的方式
- 与 NixOS 类似,它允许构建声明式可复现配置

### 我应该切换到 NixOS 吗?

- 水是湿的吗?(意为:这是理所当然的选择)

### 哪里可以学习关于 Nix 的所有内容?

#### Nix 和 NixOS

- [我的通用设置指南](file:nixos.org)
- [官方网站](https://nixos.org/)
- [官方手册](https://nixos.org/learn.html)
- [技术手册](https://nixos.org/manual/nix/stable/introduction.html)
- [软件包搜索](https://search.nixos.org/packages) 和 [选项搜索](https://search.nixos.org/options?)
- [官方 Wiki](https://wiki.nixos.org/)
- [Wiki 资源](https://wiki.nixos.org/wiki/Resources)
- [Nix Pills 教程](https://nixos.org/guides/nix-pills/)
- [相关博客](https://www.ianthehenry.com/posts/how-to-learn-nix/) [技术博客](https://christine.website/blog)
- [配置集合](https://wiki.nixos.org/wiki/Configuration_Collection)

#### Home-manager

- [官方仓库](https://github.com/nix-community/home-manager)
- [使用手册](https://nix-community.github.io/home-manager/)
- [附录 A - Nix 选项](https://nix-community.github.io/home-manager/options.xhtml)
- [附录 B - Home Manager 选项](https://nix-community.github.io/home-manager/nixos-options.xhtml)
- [附录 C - Darwin 选项](https://nix-community.github.io/home-manager/nix-darwin-options.xhtml)
- [NixOS Wiki](https://wiki.nixos.org/wiki/Home_Manager)

#### Flakes

- [NixOS Wiki](https://wiki.nixos.org/wiki/Flakes)
- [官方手册](https://nixos.org/manual/nix/stable/command-ref/new-cli/nix3-flake.html)
- [技术博客](https://www.tweag.io/blog/2020-05-25-flakes/) [博客文章](https://christine.website/blog/nix-flakes-3-2022-04-07)

#### Nix-Darwin

- [我的通用设置指南](file:darwin.org)
- [官方仓库](https://github.com/LnL7/nix-darwin/)
- [使用手册](https://daiderd.com/nix-darwin/manual/index.html)
- [Mini-Wiki](https://github.com/LnL7/nix-darwin/wiki)

#### 视频教程

- [我的个人迷你课程](https://youtu.be/AGVXJ-TIv3Y)
- [Wil T 的播放列表](https://www.youtube.com/watch?v=QKoQ1gKJY5A&list=PL-saUBvIJzOkjAw_vOac75v-x6EzNzZq)
- [Burke Libbey 的 Nixology](https://www.youtube.com/watch?v=NYyImy-lqaA&list=PLRGI9KQ3_HP_OFRG6R-p4iFgMSK1t5BHs)
- [John Ringer 的频道](https://www.youtube.com/user/elitespartan117j27/videos)

---

**文档版本**: 1.0  
**最后更新**: 2026年2月27日  
**翻译**: 基于原始 README.org 文档的专业中文本地化版本
