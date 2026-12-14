# pstack 技能地图（60 个技能 + 22 个 playbook）

English: [skills-map.md](skills-map.md) · 返回 [README.zh-CN.md](../README.zh-CN.md)

pstack 到 DSH 一共带 **60 个技能**：24 条原则、33 个专项工作流、3 个入口/总控技能；另有 **22 个 playbook** 放在 `/poteto-mode` 里，由它按任务自动调用（playbook 不是独立技能，因此没有单独的斜杠命令）。

## 启动与总控（3）

- **poteto-mode** — 总控模式：按任务匹配 playbook，组织子代理、模型和原则，把事做完并拿出证据。
- **poteto-help** — 不确定用哪个技能或 playbook 时，帮你选并给出可直接发送的提示词。
- **setup-pstack** — 检测 DSH 可用模型和推理档位，按预算写入 `~/.dsh/pstack-models.md`。

## 理解、沟通与表达（12）

- **bro** — 把上一条回复用大白话重说一遍，不讲术语。
- **how** — 讲清代码现在怎么工作、新代码该放哪里（结构、归属、分层）。
- **why** — 讲清代码为什么这样写、数字从哪来、设计取舍和回归原因。
- **teach** — 结合 `how` / `why`，把一块代码或改动讲明白。
- **recall** — 从历史会话和现场状态里重建近期上下文，交出可执行的简报。
- **ketchup** — 用简短文字和小图，把本次对话自你上次发言后的变化、以及等你决定的事项列清楚。
- **ketchup-video** — 像 `/ketchup`，但把幻灯片做成带字幕的短视频，待决事项放在下方文字里。
- **in-your-own-words** — 先用你自己的话复述用户目标和问题，确认理解一致再动手。
- **reframe** — 帮你找到描述这件事更准确的专业词汇，并重写你的表述。
- **sharpen** — 把提示词改深不改长：补上专家会考虑的材料、方法和外部检查。
- **technical-writing** — 写文档、RFC、README、PR 描述、commit message 的技术写作标准。
- **unslop** — 去掉文字里的 AI 味。

## 设计、架构与多方案评审（7）

- **architect** — 写代码前先定类型、签名和模块结构，并在实现过程中持续对齐。
- **arena** — 并行生成多个候选方案，选一个最好的作底，把其它方案的强项嫁接进来。
- **interrogate** — 让不同模型对同一个 diff 做对抗性审查，专门找盲点和漏洞。
- **swarm** — 并行派多个 worker 做切片、竞速或探索，最后汇总成一份报告。
- **figure-it-out** — 没有现成 playbook 的大型或跨模块任务，设计一条可审计的执行路线。
- **statechart** — 用 TLA+ 模型检查或 Lean 4 证明检查状态机/不变量，并画成 Mermaid 图，给出最短反例路径或未证明缺口。
- **benchmark-checklist** — 报告或使用性能数字之前，先检查测量方法、限制、误差和可重复性。

## 构建、验证与质量守护（11）

- **tdd** — 在合适场景先写失败测试再修复（只在你明确要求，或存在便宜且有价值的本地测试目标时用）。
- **create-verification-skill** — 生成项目级验证技能：让 Agent 像用户一样真正驱动 App，并留下可复查的证据。
- **maintain-verification-skill** — 定期校准验证技能和功能地图，防止它们和真实 App 脱节。
- **create-formal-verification-skill** — 为高风险、测试难覆盖的属性生成形式化验证技能。
- **maintain-formal-verification-skill** — 代码变更后同步形式化验证，并判断失败是模型漂移还是真 bug。
- **blast-radius** — 上线前找出 diff 之外可能被影响的地方，并用真实运行证明关键安全前提。
- **no-comments** — 清理注释前让独立审查者（Comment Sicko）先挑问题，再修复被接受的意见。
- **no-prose** — 审计写给 Agent 看的散落文字：能变成代码、类型、lint、测试的就编码，其余用盲测删减。
- **correct** — 找出 Agent 在本仓库反复犯的错，用架构、类型、lint 从结构上让它不可能再犯。
- **typescript-best-practices** — 读写 TypeScript 时遵循最佳实践。
- **make-bot-ui** — 做一个页面，用按钮通过 webhook 唤醒远程 Agent；DSH 版需要外部 webhook，并注意把 sender key 留在本地文件。

## 复盘、成长与记录（3）

- **automate-me** — 把你的工作习惯和偏好变成个人的 `-mode` 技能。
- **reflect** — 从刚完成的任务或对话里提炼可复用经验，落到技能编辑上。
- **show-me-your-work** — 为长任务或无人值守任务维护可审计的决策日志（每行：做了什么、为什么、证据、结果）。

## 24 条原则（`principle-*`）

原则是一页一条的“纠偏技能”，`/poteto-mode` 会在回复里引用它们；你也可以在任务中途按名字点名使用。

- **principle-attack-the-premise** — 同一前提下的多个修复反复失败时，先写下前提并直接检验它。
- **principle-boundary-discipline** — 校验集中在系统边界，内部信任已经验证过的数据。
- **principle-build-the-lever** — 非平凡工作优先造工具/脚本/证明器来批量完成或验证。
- **principle-encode-lessons-in-structure** — 同一句话写第二遍或反复纠正时，把规则编码成 lint、类型、测试或结构。
- **principle-exhaust-the-design-space** — 新交互或架构决策先做 2-3 个原型对比，不要凭感觉直接定。
- **principle-experience-first** — 产品/UX 取舍优先用户体验，少而精好过多而糙。
- **principle-explain-the-number** — 测量、相信或汇报数字前，先解释它怎么来的、是否可比。
- **principle-fix-root-causes** — 排障追到系统第一次出错的地方，从根因修。
- **principle-foundational-thinking** — 写逻辑前先定核心类型、数据结构和并发共享，地基优先。
- **principle-guard-the-context-window** — 上下文快满时，把大块工作交给子代理，主线程只留摘要。
- **principle-laziness-protocol** — 倾向删除和最小改动，别乱加抽象、层和信号传递。
- **principle-make-operations-idempotent** — 命令、生命周期步骤和处理循环要能在崩溃、重启、重试后收敛到同一状态。
- **principle-migrate-callers-then-delete-legacy-apis** — 引入新内部 API 时，同一波迁移调用方并删掉旧 API，不留兼容层。
- **principle-minimize-reader-load** — 减少阅读者要跨的层数和脑中隐藏状态，能合并就合并。
- **principle-model-the-domain** — 写状态逻辑、多分支或重复形状假设时，先把领域模型建对。
- **principle-never-block-on-the-human** — 可逆的事别问“要不要做”，直接做。
- **principle-outcome-oriented-execution** — 计划内的重写/迁移直接奔向目标架构，不为平滑的中间态妥协。
- **principle-prove-it-works** — 宣布完成前用真实产物验证（跑功能、读真实值、看 diff），不要用代理指标。
- **principle-redesign-from-first-principles** — 新需求接入旧设计时，从第一性原理重新设计。
- **principle-separate-before-serializing-shared-state** — 并发写共享状态时先消除共享，再考虑结构化串行。
- **principle-sequence-verifiable-units** — 多步工作、提交和 PR 拆成每一步都可验证的小单元。
- **principle-subtract-before-you-add** — 加功能或重构前先删死代码、冗余校验和桩引用。
- **principle-test-behavior-not-implementation** — 测试写用户可观察的行为，不锁死实现细节。
- **principle-type-system-discipline** — 用类型让非法状态不可表示，善用品牌类型和穷尽检查。

## 22 个 playbook（都在 `/poteto-mode` 内）

用自然语言描述任务，`/poteto-mode` 会自动匹配；也可以直接说“用 X playbook”。

- **authoring-a-skill** — 新建或修改一个技能
- **autonomous-run** — 围绕明确的完成条件，自主运行一个任务
- **autopilot-full** — 全自动推进一个队列：开 PR、验证、看护、合并
- **autopilot-stack** — 自动推进队列，但停在合并之前
- **babysit** — 看护一个 PR 到 merge-ready（不自动合并）
- **bug-fix** — 先复现，再修，再验证
- **eval** — 用对照/盲测评估技能或方案是否真的有效
- **feature** — 新功能开发
- **hillclimb** — 指标或性能爬山优化
- **investigation** — 只读调查
- **multi-phase-plan** — 多阶段或堆栈 PR 的书面计划
- **opening-a-pr** — 开一个聚焦的 PR
- **pause-safely** — 安全暂停并写好恢复笔记
- **perf-issue** — 性能问题排查
- **prototype** — 先做原型验证设计
- **refactoring** — 重构
- **runtime-forensics** — 运行时取证
- **session-pickup** — 接手另一个会话/分支
- **shipping** — 落地并合并一组堆叠 PR
- **trace-forensics** — 追踪取证
- **visual-parity** — 视觉还原对齐
- **worktree-cleanup** — 清理 git worktree

## 说明

- 60 个技能中，59 个保持上游设计为“用户手动调用”（`disable-model-invocation: true`）；`/setup-pstack` 可由自然语言自动触发。
- 完整适配说明见 [docs/harness/dsh.md](harness/dsh.md)，上游来源与改动见 [NOTICE.md](../NOTICE.md)，上游版本基线见 [UPSTREAM.md](../UPSTREAM.md)。
