# pstack 的 DSH 移植

把 [pstack](https://github.com/cursor/plugins/tree/main/pstack)（poteto / Lauren Tan 的 Agent 技能栈）移植到 **DeepSeek Harness（DSH）**。

pstack 本体就是一堆 `skills/<名字>/SKILL.md`。这个仓库保留技能原文，去掉 Cursor 专属的管线，补上 DSH 的适配层。

**状态：v1。** 60 个技能已经导入，凡是写死 Cursor 工具、子代理字段、模型名或路径的技能都已逐行改成 DSH 写法；仅剩的宿主专有名词都记在 [docs/harness/dsh.md](docs/harness/dsh.md) 的映射表里。

## 安装

```sh
git clone https://github.com/songoao25/dsh-pstack.git
cd dsh-pstack
./install.sh            # 软链到 ~/.dsh/skills
./install.sh --copy     # 复制而不是软链
./install.sh --list     # 只看会装什么
./install.sh --uninstall
```

装完开一个新的 DSH 会话。技能用 `/名字` 调起；大部分带 `disable-model-invocation: true`，也就是只能手动调、不自动触发——这是 pstack 的设计。

## 用法

```
/poteto-mode 修这个 bug，先复现
/why 这个缓存为什么每 750ms 刷一次
/tdd 先写失败的测试
```

每个会话读一次 [docs/harness/dsh.md](docs/harness/dsh.md)，里面把技能里出现的 Cursor 工具、子代理字段、模型名和路径都映射到了 DSH。

## 与 Cursor 的差异

| 项 | Cursor | DSH |
| --- | --- | --- |
| 工具调用 | 直接调工具 | 只有一个 `run_code`，里面调 `tools.*` |
| 子代理 | `Task` + agent 文件 | `subagent` / `subagent_fork`，角色写进 prompt |
| 模型 | 固定 slug | `list_subagent_models` + 每次传 `provider/model` |
| 模式 | 自定义模式 | 每个任务打一次 `/poteto-mode` |
| 分发 | 插件市场 | `install.sh` 装进 `~/.dsh/skills` |

## 目录

```
skills/       60 个技能
agents/       子代理角色文本（DSH 没有 agent 定义文件）
docs/         指南 + 各宿主适配
install.sh    DSH 安装器
```

## 署名

MIT，上游作者 Lauren Tan，详见 [NOTICE.md](NOTICE.md)。
