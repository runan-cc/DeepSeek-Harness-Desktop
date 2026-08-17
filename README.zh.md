# DeepSeek Harness 桌面版

[English](README.md) | 中文

**DeepSeek Harness 桌面版** 是开源 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)（`dsh`）智能体框架的 Windows 桌面发行版，提供一键安装包。

它采用**一切皆插件**的架构，由 [Cordis](https://github.com/cordiverse/cordis) 驱动。

## 下载

Windows 安装包请到 [Releases](https://github.com/runan-cc/DeepSeek-Harness-Desktop/releases) 页面下载。

## 运行

### Windows 安装包

从 Releases 下载 `DeepSeek-Harness-Desktop-0.1.0-rc.5.exe` 并运行。安装后使用 `bin/start.ps1` / `bin/stop.ps1` 启动与停止 Web UI。

### 通过 `npm` 运行

安装 `Node.js`，然后运行：

```sh
npx @deepseek-ai/dsh web
```

该命令会启动 Web UI，默认地址为 `http://127.0.0.1:3080`。详见 [Web UI 指南](docs/user/guide/index.md)。

### 从源码运行

```sh
git clone https://github.com/runan-cc/DeepSeek-Harness-Desktop.git
cd DeepSeek-Harness-Desktop
pnpm install
pnpm run build
pnpm dsh web
```

## 开发

请先阅读[开发指南](docs/development.md)与[架构文档](docs/architecture.md)。面向 agent：请遵循 [AGENTS.md](AGENTS.md)。

## 参与贡献

参见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可证

[MIT](LICENSE)。本项目基于 DeepSeek AI 的 [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)。第三方依赖及其许可证见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
