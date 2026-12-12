# BT192 Switch

<img src="构建脚本/v3/v3_026/res/drawable-nodpi/bt192_switch.png" width="96" alt="BT192 Switch">

BT192 Switch 是一款 Android 蓝牙音频工具。已关联的耳机连接后，如果系统、耳机和当前编码都支持，应用会自动尝试切换至 **192 kHz**。你可以为每副耳机单独开启自动切换，也可以拖动设备卡片调整顺序。

## 下载与升级

**[V3.2 正式版](https://github.com/Slacom/Bt192-Auto-Switch/releases/tag/v3.2)** · 2026 年 12 月 12 日 · 版本码 `103` · 包名 `bt192.auto`

| 选择一个 APK 下载 | 界面特点 |
| --- | --- |
| [Classic 经典版](https://github.com/Slacom/Bt192-Auto-Switch/releases/download/v3.2/BT192-Switch-3.2-Classic.apk) | 跟随系统深浅色设置，启动界面、系统栏和控件同步适配 |
| [LiquidGlass 液态玻璃版](https://github.com/Slacom/Bt192-Auto-Switch/releases/download/v3.2/BT192-Switch-3.2-LiquidGlass.apk) | 液态玻璃风格，底部三个标签支持读屏识别、焦点切换和选中状态提示 |

两个版本使用相同的包名和签名，不能同时安装。下载后可用 [SHA-256 校验文件](https://github.com/Slacom/Bt192-Auto-Switch/releases/download/v3.2/BT192-3.2-SHA256SUMS.txt) 检查 APK 完整性。

- **从 V3.1 升级**可直接覆盖安装。V3.2 沿用 V3.1 的发布证书。
- **从 V3.0 升级**需先记录配置，再卸载旧版并安装 V3.2。由于签名已变更，无法直接覆盖。卸载会清除应用数据，安装后需重新关联耳机并授权。

## V3.2 共同改进

- 判断是否支持 192 kHz 时，只采用与当前 LHDC V5 编码匹配的能力信息。切换后再次读取系统状态，确认实际采样率。
- 修复历史设备记录影响空列表显示的问题。
- 按系统实际状态显示电池优化豁免情况。厂商省电和自启动设置仍需手动确认。

## 使用方法

1. 在系统蓝牙设置中完成耳机配对。
2. 打开 BT192 Switch，点击 **发现并关联耳机**，按系统提示完成关联。
3. 根据应用提示授予附近设备权限、开启无障碍服务，并检查后台运行设置。
4. 打开对应耳机的 **自动切换** 开关。
5. 后续连接耳机时，应用会在条件满足时自动执行切换。

首次使用建议确认耳机实际支持的编码与采样率。若系统对后台运行有限制，请检查电池优化及相关省电设置。

## 兼容性

项目此前记录了以下测试设备。V3.2 已通过初步验证，尚无两个版本在各设备上的完整回归记录。

| 设备 | 类型 |
|---|---|
| 小米15 | 手机 |
| 小米Pad 7S Pro | 平板 |

其他设备尚未验证。实际效果还取决于系统版本、耳机和蓝牙编码配置，不保证所有设备组合均兼容。

## 使用须知

- 切换至 192 kHz 需要系统、耳机及当前编码配置共同支持，应用无法突破硬件或系统限制。
- 采样率设置不等于音质保证，也不代表码率会同时提高。
- 系统更新、蓝牙编码变化或后台限制可能影响自动切换效果。
- 不建议同时启用多个自动控制同一副耳机的工具，以免设置相互覆盖。

## 构建

当前仓库的 [v3_026 源码](构建脚本/v3/v3_026/) 对应 **V3.0 核心逻辑**。V3.2 两个版本的完整源码尚未同步，无法仅凭当前仓库重建正式版。[V3.2 路线图](文档/V3.2路线图.md) 保留了早期规划，已发布功能以 [Release 说明](https://github.com/Slacom/Bt192-Auto-Switch/releases/tag/v3.2) 为准。

### 运行主机测试

在仓库根目录执行以下命令。测试仅依赖 Python 3 标准库，覆盖资源打包、对齐和源码哈希等检查，无需连接 Android 设备。

```bash
python3 -B -m unittest discover -s 构建脚本/v3/v3_026/tests -v
```

### 配置 Android 命令行工具

在 Linux x86_64 环境中准备好 Bash、Python 3、curl、tar、gzip、unzip 和 sha256sum，首次安装需要联网。在仓库根目录执行以下命令，让当前 Bash 会话也能使用新工具。

```bash
bash .agents/setup-android-env.sh
source "$HOME/.local/share/android-tools/env.sh"
```

[安装脚本](.agents/setup-android-env.sh) 配置 Smali 和 Baksmali 3.0.10、Apktool 3.0.3，按需补齐 Android SDK 35 和 JDK 21，并运行主机测试。后续非交互式 Bash 会话可单独执行上面的 `source` 命令。

旧版 `v3_026/build.py` 从 `prepare` 阶段起就需要手动开启本机 MT MCP，并确保服务能读取构建目录。详见[仓库使用与验证边界](文档/仓库使用与验证边界.md)。[V3.2 签名工作流](.github/workflows/sign-3.2.yml) 仅处理已知哈希的两个未签名 APK，不编译源码。

## 问题反馈

遇到问题可在[Issues](https://github.com/Slacom/Bt192-Auto-Switch/issues)中反馈。建议提供应用版本、界面风格（Classic 或 LiquidGlass）、设备型号、系统版本、耳机型号、所用编码以及问题出现的步骤；提交截图或日志前请遮盖蓝牙地址等个人信息。

## 声明与许可

BT192 Switch 是非官方应用，与相关耳机、芯片及编码器厂商不存在隶属、赞助或认可关系。文中第三方名称仅用于技术说明，相关权利归各自权利人所有。

第三方组件遵循各自的许可要求，详见[第三方声明](<构建脚本/v3/v3_026/licenses/THIRD_PARTY_NOTICES.txt>)及[Apache License 2.0](<构建脚本/v3/v3_026/licenses/Apache-2.0.txt>)。本项目自有代码及素材未另行授予统一开源许可证，公开源码不等同于允许任意再许可或再分发。
