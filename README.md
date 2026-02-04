
[English Version](#-english-version) | [中文版本](#-中文版本)

---

<a name="english-version"></a>

## 🇬🇧 English Version

### 📌 Overview

This script is a robust, one-click automation tool for Windows users to manage the **Google Chrome Glic (AI Assistant)**. It allows users to force-enable the Glic feature and switch the browser environment to **English (US)**, or restore it back to **Chinese (Simplified)** with a single command.

### ✨ Key Features

* **Dual Mode**: Easily switch between "Enable Glic (English)" and "Restore Default (Chinese)".
* **Deep Patching**: Modifies `Local State` and `Preferences` across all Chrome channels (Stable, Canary, Dev, Beta).
* **Ultimate Compatibility**: Fixed the `Unexpected token '?'` error by using legacy PowerShell syntax.
* **Auto-Restart**: Automatically closes and reopens Chrome to apply changes.

### 💻 System Requirements

| Component | Minimum Requirement | Recommended |
| --- | --- | --- |
| **Operating System** | Windows 7 SP1 / 8 / 10 / 11 | Windows 10 or 11 |
| **PowerShell** | **Version 2.0** (Standard) | **Version 5.1** (Pre-installed) |
| **CMD** | Standard Windows Command Prompt | - |
| **Google Chrome** | Version 131.x or higher | Latest Stable/Canary |

### 🚀 How to Use

1. **Run the Script**: Right-click [enable-chrome-ai.ps1](enable-chrome-ai.ps1) and choose **Run with PowerShell** (or run it from PowerShell).
2. **Choose Option** (interactive menu):
* Press `1` to Enable Glic & English UI.
* Press `2` to Restore Chinese UI & Disable Glic.
* Press `3` to print current status without modifying files.


4. **Wait**: The script will handle process termination and file patching automatically.

### ⚠️ Important Notes

* **Admin Rights**: You **must** run this as an administrator to allow the script to close Chrome and write to system folders.
* **Network**: Glic requires a **US-based IP address** (VPN/Proxy) to function correctly after activation.
* **Backup**: It is recommended to save your work in Chrome before running, as the script forces a browser restart.

### 🛠 Troubleshooting / 故障排除
If the Glic icon still doesn't appear after successfully running the script, please check the following:

1. **Check Chrome Version**
* Glic requires **Chrome 131** or higher.
* Go to `Settings` -> `About Chrome` to verify your version.


2. **Verify Network & IP (Most Common)**
* Glic is currently geofenced to the **United States**.
* Ensure your VPN/Proxy is set to **Global Mode** with a **US IP address**.
* Visit [whatismyipaddress.com](https://whatismyipaddress.com) to confirm your location shows as the United States.


3. **Google Account Requirements**
* You must be **signed in** to your Google account.
* **Workspace Accounts**: If you are using a company or school account, your administrator may have disabled experimental AI features. Try using a personal `@gmail.com` account.


4. **Hardware Acceleration**
* Glic relies on browser rendering. Ensure `Settings` -> `System` -> `Use graphics acceleration when available` is turned **ON**.


5. **Manual Flag (If needed)**
* If the script runs but nothing happens, try typing `chrome://flags/#glic` in the address bar and setting it to **Enabled**.

---

<a name="中文版本"></a>

## 🇨🇳 中文版本

### 📌 工具简介

本脚本是专为 Windows 用户设计的 Chrome **Glic AI 助手** 一键管理工具。V4 兼容版解决了旧版本在不同 PowerShell 环境下的语法冲突，支持一键强开 Glic 助手并切换至**美国英语**环境，或一键还原至**简体中文**原始设置。

### ✨ 核心功能

* **双模式切换**：支持“开启 Glic (英文)”与“还原默认 (中文)”双向操作。
* **深度打补丁**：自动识别并修改所有 Chrome 版本（稳定版、Canary、开发版、Beta）的配置文件。
* **终极兼容性**：弃用了高版本 PowerShell 的三元运算符，解决了 `Unexpected token '?'` 报错，适配老旧系统。
* **全自动执行**：自动关闭 Chrome 进程、修改配置并重启浏览器。

### 💻 环境要求

| 组件 | 最低要求 | 推荐方案 |
| --- | --- | --- |
| **操作系统** | Windows 7 SP1 / 8 / 10 / 11 | Windows 10 或 11 |
| **PowerShell** | **2.0 版本** (系统自带) | **5.1 版本** (Win10/11 预装) |
| **CMD** | 标准 Windows 命令提示符 | - |
| **Google Chrome** | 131.x 或更高版本 | 最新稳定版或 Canary 版 |

### 🚀 使用方法

1. **运行脚本**：右键 [enable-chrome-ai.ps1](enable-chrome-ai.ps1)，选择“使用 PowerShell 运行”（或在 PowerShell 中执行）。
2. **菜单选择**（交互菜单）：
* 按 `1`：开启 Glic 助手 + 英文界面。
* 按 `2`：关闭 Glic 助手 + 还原中文界面。
* 按 `3`：仅查看当前状态（不修改文件）。


4. **等待完成**：脚本会自动处理所有逻辑并重启 Chrome。

### ⚠️ 注意事项

* **管理员权限**：由于需要关闭进程和读写用户数据目录，**必须右键以管理员权限运行**。
* **网络环境**：Glic 助手激活后，通常需要**美国 IP 环境**（全局代理）才能正常加载 AI 内容。
* **数据保存**：执行时会强制关闭 Chrome，请务必在运行前保存好网页中的未竟工作。


### 🛠故障排除
如果脚本运行成功但 Chrome 中仍未出现 Glic 图标，请按以下步骤排查：

1. **检查 Chrome 版本**
* Glic 功能需要 **Chrome 131** 或更高版本。
* 进入 `设置` -> `关于 Chrome` 查看版本号。


2. **网络与 IP 归属地（最常见原因）**
* Glic 目前仅限 **美国** 地区。
* 请确保你的代理工具开启了**全局模式**，且节点位于**美国**。
* 访问 [ip138.com](https://ip138.com) 或 [whatismyipaddress.com](https://whatismyipaddress.com) 确认显示的地理位置为美国。


3. **Google 账号限制**
* 必须处于**已登录**状态。
* **企业/教育账号**：如果你使用的是公司或学校账号，管理员可能禁用了实验性 AI 功能。请尝试切换至个人 `@gmail.com` 账号。


4. **硬件加速**
* Glic 需要调用图形渲染。请确保 `设置` -> `系统` -> `在可用时使用图形加速` 已**开启**。


5. **手动开启 Flag（备选方案）**
* 如果脚本执行后仍无效果，可在地址栏输入 `chrome://flags/#glic`，将其设置为 **Enabled**，然后点击 Relaunch 重启。


### ⚠️ Common Script Errors / 常见脚本执行错误

* **"Access Denied" / 拒绝访问**:
* **Reason**: You didn't run as Administrator.
* **Solution**: Right-click the `.bat` file and choose **Run as Administrator**.


* **"File in use" / 文件被占用**:
* **Reason**: A background Chrome process is still locked.
* **Solution**: Open Task Manager (Ctrl+Shift+Esc), end all "Google Chrome" tasks manually, and run the script again.



---

## ⚖️ Copyright & License / 版权与授权

### English
- **Copyright**: © 2026 [Your Name/Handle]. All rights reserved.
- **Secondary Creation**: Any derivative works, secondary creation, or redistribution of this script in any form is **strictly prohibited** without explicit written authorization from the original author.
- **Disclaimer**: This tool is provided for educational and experimental purposes only. The author is not responsible for any data loss or issues caused by the use of this script.

### 中文
- **版权所有**：© 2026 [您的名字/昵称]。保留所有权利。
- **二次创作授权**：
    - 本脚本受版权保护。
    - **严禁**未经授权擅自对本脚本进行二次创作、逻辑修改后重新发布或用于任何形式的商业用途。
    - 如需进行二次开发、整合或大面积转载，**必须**事先联系原作者并获得授权。
- **免责声明**：本工具仅供学习和实验研究使用。作者不对因使用本脚本导致的任何数据丢失或浏览器异常负责。使用前请自行评估风险。


