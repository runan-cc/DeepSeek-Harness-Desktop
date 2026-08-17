# DeepSeek Harness 桌面版

English | [中文](README.zh.md)

**DeepSeek Harness 桌面版** is the Windows desktop distribution of the open-source [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) (`dsh`) agent framework, packaged with a one-click installer.

It is built on an architecture where **everything is a plugin**, powered by [Cordis](https://github.com/cordiverse/cordis).

## Download

Get the latest Windows installer from [Releases](https://github.com/runan-cc/DeepSeek-Harness-Desktop/releases).

## Run

### Windows installer

Download `DeepSeek-Harness-Desktop-0.1.0-rc.5.exe` from Releases and run it. After installation, start and stop the Web UI with `bin/start.ps1` and `bin/stop.ps1`.

### From `npm`

Install `Node.js`, then run:

```sh
npx @deepseek-ai/dsh web
```

This starts the Web UI at `http://127.0.0.1:3080` by default. See the [Web UI guide](docs/user/guide/index.md).

### From source

```sh
git clone https://github.com/runan-cc/DeepSeek-Harness-Desktop.git
cd DeepSeek-Harness-Desktop
pnpm install
pnpm run build
pnpm dsh web
```

## Development

Start with the [development guide](docs/development.md) and the [architecture documentation](docs/architecture.md). For agents, follow [AGENTS.md](AGENTS.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Based on [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) by DeepSeek AI. Third-party notices are in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
