# pstack 的 DSH 移植

中文 | [English](README.md)

把 [pstack](https://github.com/cursor/plugins/tree/main/pstack)（poteto / Lauren Tan 的 Agent 技能栈）移植到 **DeepSeek Harness（DSH）**。

pstack 本体就是一堆 `skills/<名字>/SKILL.md`。这个仓库保留上游的工作流，把 Cursor 专属的工具名、路径、模型路由和宿主假设改写成 DSH 写法。已在 **DSH 0.3.0-rc.2** 上验证。每个会话读一次 [docs/harness/dsh.md](docs/harness/dsh.md) 查看 DSH 映射。

**状态：v1.0。** 60 个上游技能已全部导入。与上游一致：59 个技能保持“只能手动调用”（`disable-model-invocation: true`），`/setup-pstack` 可由自然语言触发。上游跟踪记录见 [UPSTREAM.md](UPSTREAM.md)；运行 `./scripts/check-upstream.sh` 检查上游或镜像是否有更新。

## 安装

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # 软链到 $DSH_HOME/skills（默认 ~/.dsh/skills）
./install.sh --copy     # 复制而不是软链
./install.sh --list     # 只看会装什么
./install.sh --uninstall
```

支持 `DSH_HOME`（默认 `~/.dsh`）。装完开一个新的 DSH 会话。技能用 `/名字` 调起；大部分只能手动调用，这是 pstack 的设计。

## 用法

先运行 `/setup-pstack`（选推理预算），再做非平凡任务时用 `/poteto-mode`，或直接调一个技能：

```
/poteto-mode 修这个 bug，先复现
/why 这个缓存为什么每 750ms 刷一次
/tdd 先写失败的测试
```

## 跟踪上游

pstack 上游在 `cursor/plugins/pstack`，另有镜像 `backnotprop/pstack`。[UPSTREAM.md](UPSTREAM.md) 记录导入的版本与提交；`./scripts/check-upstream.sh` 会获取上游和镜像当前版本，有变化时提示需要审查/移植。移植新版本时更新 `skills/`、`agents/`、`docs/`、`UPSTREAM.md` 和 [NOTICE.md](NOTICE.md)，再跑本地检查。

## 与 Cursor 的差异

| 项 | Cursor | DSH |
| --- | --- | --- |
| 工具调用 | 直接调工具 | PTC 预设下只有一个 `run_code`，里面调 `tools.*` |
| 子代理 | `Task` + agent 文件 | `subagent` / `subagent_fork`，角色写进 prompt |
| 模型 | 固定 slug | `list_subagent_models` + 每次传 `provider/model`，推理档位按该路由实际支持值 |
| 模式 | 自定义模式 | 每个任务打一次 `/poteto-mode`；DSH 有自己的预设和 Plan Mode |
| 分发 | 插件市场 | `install.sh` 装进 `~/.dsh/skills` |

## 目录

```
skills/       60 个技能，按 DSH 改写工具名、路径和模型
agents/       子代理角色文本（DSH 没有 agent 定义文件）
docs/         上游指南 + DSH 与其它宿主适配
scripts/      check-upstream.sh
install.sh    DSH 安装器
UPSTREAM.md   上游基线与跟踪说明
```

## 署名

MIT。上游作者 Lauren Tan；独立镜像维护者 backnotprop 与贡献者。完整来源与改动见 [NOTICE.md](NOTICE.md)。
