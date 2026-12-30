# pstack for DeepSeek Harness

[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/forks)
[![Last commit](https://img.shields.io/github/last-commit/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/commits)
[![Issues](https://img.shields.io/github/issues/songoao25/dsh-pstack)](https://github.com/songoao25/dsh-pstack/issues)

[English](README.md) | **简体中文**

**让 DSH 里的 AI 像一位靠谱的资深工程师那样干活：先复现，再规划，动手实现，在真实环境里验证，经过独立审查，最后带着证据交付。**

这是 [pstack](https://github.com/cursor/plugins/tree/main/pstack) —— Lauren Tan（poteto，土豆姐）的 Agent 技能栈 —— 的 **DeepSeek Harness（DSH）移植版**。它不是一堆零散提示词，而是一套互相配合的工作流系统：

- **60 个技能**：24 条一页一条的原则（principles）+ 33 个专项工作流 + 3 个入口/总控技能。
- **22 个 playbook**（都在 `/poteto-mode` 里）：修 bug、做功能、重构、调查、性能、评测、发布、自动驾驶等。
- **DSH 原生适配**：工具调用、子代理、worktree、模型路由、聊天记录、安装/卸载、上游跟踪，已在 **DSH 0.3.0-rc.2** 上验证；2026-12-30 针对 **DSH 0.4.0-rc.2** 更新兼容说明：60 个技能经 DSH 自带技能加载器全部加载通过，工具映射也已复核；完整工作流未逐条重跑。
- **分两部分授权**：上游 pstack 仍为 MIT；本 DSH 移植改动采用 MITNC-1.0（MIT + No Claude），保留上游署名，历史干净可审计。

## 它到底有没有用？

**有用，但只对“不是随手改一行”的任务明显有用。** 它的价值不是让模型变聪明，而是给强模型套上“工程纪律”：先复现、再改；该写测试写测试；需要时生成真实验证技能；用多方案/多模型对抗审查；把关键决定记录成证据；在真实产物上证明它真的能工作。强模型在没有约束时最容易栽在这些地方。

它**不是魔法**，也不适合所有消息：改错别字、问一个小问题、随手试试，用 pstack 只会更慢、更费 token。效果取决于 DSH 背后的模型，以及你有没有给出清楚的“完成标准”。目标含糊时它依然会含糊，但会更诚实地追问、反驳和说明哪里没验证。

## 能解决哪些痛点？

| 痛点 | pstack 怎么治 |
| --- | --- |
| “它说做完了，其实根本没验证。” | **验证优先**：先复现再修、能低成本写测试就写、生成真实 App 验证技能、用形式化验证兜底高风险属性、先审性能数字再行动。 |
| “它自己审自己，永远看不出自己的 bug。” | **独立判断**：`arena` 并行出多个候选方案；`swarm` 并行覆盖/竞速；`interrogate` 让不同模型对抗审查；`blast-radius` 查 diff 之外还会坏什么。 |
| “长任务跑着跑着就偏了、忘了上下文、悄悄做决定。” | `recall` / `reflect` 重建上下文；`show-me-your-work` 决策日志；上下文窗口、可验证小步等原则；接续会话和暂停恢复的 playbook。 |
| “到处是注释、过度设计、一股 AI 味。” | `no-comments`、`no-prose`、`unslop`，加上懒惰协议、先减后加、测行为不测实现等原则，以及技术写作标准。 |
| “技能太多，不知道该用哪个。” | `/poteto-mode` 自动挑 playbook、按步骤加载对应技能和原则；拿不准时问 `/poteto-help`。 |
| “Cursor 的技能在 DSH 里水土不服。” | 完整 DSH 适配：`run_code`、`subagent`/`subagent_fork`、`enter_worktree`、模型发现与路由、DSH 聊天记录、`/` 菜单行为、安装/卸载脚本。 |
| “旧技能、旧配置混在一起，拖累新模型表现。” | 一份干净的精选栈：只保留 60 个核心技能，没有历史杂物，并持续跟踪上游更新。 |

## 适合谁 / 不适合谁

**适合：** 复杂开发、排障、重构、迁移、性能优化、设计决策、代码评审、看护 PR、需要查资料的改动，以及任何“你会验收”或“你要放着让它自己跑”的任务。

**不适合：** 一行小修改、简单问答、不需要验证的随手实验，或者上下文预算非常紧、不能多花子代理和审查开销的会话。

## 三步开始用

一条命令（npm）：

```sh
npx @songoao25/dsh-pstack
```

会把 60 个技能复制进 `$DSH_HOME/skills`（默认 `~/.dsh/skills`）。加 `--link` 改为软链，`--list` 查看状态，`--uninstall` 只删 pstack 自己管理的内容。

或者从 clone 开始：

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # 软链到 $DSH_HOME/skills（默认 ~/.dsh/skills）
```

不想用 git：去 [v1.0.0 发布页](https://github.com/songoao25/dsh-pstack/releases/tag/v1.0.0) 下载 `pstack-dsh-1.0.0.zip`，解压后运行 `./install.sh`。

新开一个 DSH 会话，然后：

```text
/setup-pstack                                  # 选一次推理预算和模型路由
/poteto-mode 修这个 bug，先复现            # 自动匹配 Bug fix 等 playbook
```

更多例子：

```text
/poteto-mode 设计这个模块，用 arena 和 interrogate 审一遍
/how 这个缓存失效逻辑是怎么工作的？
/why 为什么缓存每 750ms 刷一次？
/tdd 先写失败的测试
/interrogate 审一下这个分支，尽量把它弄坏
```

`./install.sh --copy` 用复制安装，`--list` 查看状态，`--uninstall` 只删 pstack 自己管理的内容。装完要新开 DSH 会话。

## 60 个技能都是什么？

| 分组 | 数量 | 包含 |
| --- | ---: | --- |
| 启动与总控 | 3 | `/poteto-mode`、`/poteto-help`、`/setup-pstack` |
| 理解、沟通与表达 | 12 | `how`、`why`、`teach`、`recall`、`bro`、`ketchup`、`ketchup-video`、`in-your-own-words`、`reframe`、`sharpen`、`technical-writing`、`unslop` |
| 设计、架构与多方案评审 | 7 | `architect`、`arena`、`interrogate`、`swarm`、`figure-it-out`、`statechart`、`benchmark-checklist` |
| 构建、验证与质量守护 | 11 | `tdd`、`create-verification-skill`、`maintain-verification-skill`、`create-formal-verification-skill`、`maintain-formal-verification-skill`、`blast-radius`、`no-comments`、`no-prose`、`correct`、`typescript-best-practices`、`make-bot-ui` |
| 复盘、成长与记录 | 3 | `automate-me`、`reflect`、`show-me-your-work` |
| 24 条原则 | 24 | `principle-*`，一页一条，用来在任务中途纠偏 |
| Playbook（在 `/poteto-mode` 内） | 22 | bug fix、feature、refactor、investigation、perf、eval、shipping、autopilot、session pickup、worktree cleanup 等 |

完整逐项说明见：[docs/skills-map.zh-CN.md](docs/skills-map.zh-CN.md)（中文）· [docs/skills-map.md](docs/skills-map.md)（English）。

## 跟踪上游更新

pstack 上游在 `cursor/plugins/pstack`，独立镜像在 `backnotprop/pstack`。[UPSTREAM.md](UPSTREAM.md) 记录导入版本（`0.15.51`）与提交；运行 `./scripts/check-upstream.sh` 会检查上游和镜像是否有新版本，并提示需要审查/移植。

## 和 Cursor 版有什么不同

| 项 | Cursor | DSH |
| --- | --- | --- |
| 工具调用 | 直接调工具 | PTC 预设下只有一个 `run_code`，里面调 `tools.*` |
| 子代理 | `Task` + agent 文件 | `subagent` / `subagent_fork`，角色写进 prompt |
| 模型 | 固定 slug | `list_subagent_models` + 每次传 `provider`/`model`，推理档位按该路由实际支持值 |
| 模式 | 自定义模式 | 每个任务打一次 `/poteto-mode`；DSH 有自己的预设和 Plan Mode |
| 分发 | 插件市场 | `install.sh` 装进 `~/.dsh/skills` |

细节见 [docs/harness/dsh.md](docs/harness/dsh.md)。

## 目录结构

```text
skills/       60 个技能（工具名、路径、模型已按 DSH 改写）
agents/       子代理角色文本（DSH 没有 agent 定义文件）
docs/         使用指南、技能地图、DSH 与其它宿主适配
scripts/      check-upstream.sh
install.sh    DSH 安装器
UPSTREAM.md   上游基线与更新说明
```

## 署名

上游 pstack 作者 Lauren Tan（poteto）的原作仍按原始 MIT 许可（[LICENSE-MIT](LICENSE-MIT)）；独立镜像由 backnotprop 与贡献者维护。本仓库的 DSH 移植改动采用 MITNC-1.0（见下方许可证）。完整来源与改动见 [NOTICE.md](NOTICE.md)。

## 社区贡献与致谢

<!-- COMMUNITY-CREDITS:START -->

感谢每一位通过代码、报告、测试、建议和有价值的问题帮助项目的人。未直接合并的 PR 也可以获得如实致谢；这不是 Git 提交作者统计。

目前尚无核实的外部贡献记录。欢迎通过 Issue 或 PR 分享你的发现。

[贡献依据与记录](CONTRIBUTORS.md) · [贡献指南](CONTRIBUTING.md)

<!-- COMMUNITY-CREDITS:END -->

## 许可证

采用 [MITNC-1.0](LICENSE)（MIT + No Claude）许可：除 Anthropic, PBC 及其关联方外，任何人均可按 MIT 式条款使用。上游部分仍按其原始 MIT 许可；见 [LICENSE-MIT](LICENSE-MIT) 与 [NOTICE.md](NOTICE.md)。
