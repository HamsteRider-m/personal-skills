# Personal Skills Manifest

**Last Updated**: 2026-04-17  
**Total Skills**: 15

## Core Skills

### deep-learning
- **Path**: `skills/core/deep-learning/`
- **Status**: `active`
- **Role**: NotebookLM-centered orchestrator
- **Dependencies**: content-bridge, notebooklm-py
- **Notes**: 正在重构为依赖外部摄取 skills

### browser-plus
- **Path**: `skills/core/browser-plus/`
- **Status**: `stable`
- **Role**: 智能浏览器自动化
- **Dependencies**: agent-browser, OpenClaw native browser
- **Notes**: 自动路由到最优浏览器实现

### vps-network-diagnostics
- **Path**: `skills/core/vps-network-diagnostics/`
- **Status**: `active`
- **Role**: VPS 网络测试与代理节点故障排查
- **Dependencies**: curl, iproute2, ping, systemctl, nexttrace/yabs/check.unlock.media（按需）
- **Notes**: 优先做轻量基线采集，再按症状选择路由、解锁、吞吐或协议层测试

## Content Skills

### bilibili-subtitle
- **Path**: `skills/content/bilibili-subtitle/`
- **Status**: `stable`
- **Role**: B站视频字幕提取与转录
- **Dependencies**: Dashscope API
- **Notes**: 可被 deep-learning 和其他 skills 复用

### jina-reader
- **Path**: `skills/content/jina-reader/`
- **Status**: `stable`
- **Role**: 网页内容提取
- **Dependencies**: Jina AI API
- **Notes**: 未来可能被 web-reader 整合

## Productivity Skills

### dev-workflow
- **Path**: `skills/productivity/dev-workflow/`
- **Status**: `stable`
- **Role**: 开发流程管理
- **Dependencies**: git, gh CLI
- **Notes**: Issue-driven development

## Integration Skills

### notebooklm-suite
- **Path**: `skills/integrations/notebooklm-suite/`
- **Status**: `under-review`
- **Role**: NotebookLM 集成套件
- **Dependencies**: notebooklm-py
- **Notes**: 边界待厘清，可能被 deep-learning 吸收

---

## Planned Skills (待创建)

### ~~content-bridge~~ ✅ 已完成
- **Path**: `skills/content/content-bridge/`
- **Status**: `stable`
- **Phase**: Phase 1 完成

### ~~weixin-extractor~~ ✅ 已完成
- **Path**: `skills/content/weixin-extractor/`
- **Status**: `active`
- **Phase**: Phase 2 完成

### ~~youtube-transcript~~ ✅ 已完成
- **Path**: `skills/content/youtube-transcript/`
- **Status**: `active`
- **Phase**: Phase 2 完成

### ~~web-reader~~ ✅ 已完成
- **Path**: `skills/content/web-reader/`
- **Status**: `active`
- **Phase**: Phase 2 完成

### ~~document-parser~~ ✅ 已完成
- **Path**: `skills/content/document-parser/`
- **Status**: `active`
- **Phase**: Phase 2 完成

---

## Migration Queue (待迁移)

### ~~ultimate-search~~ ✅ 已完成
- **Path**: `skills/content/ultimate-search/`
- **Status**: `stable`
- **Source**: Migrated from ~/.openclaw/skills/
- **Notes**: 保留 3 个增强 commits（agent-browser 集成、X/Twitter 路由、Tavily key 健壮性）
- **Phase**: Phase 4 完成

### obsidian-assistant
- **Path**: `skills/productivity/obsidian-assistant/`
- **Status**: `needs-refresh`
- **Notes**: 已在库中，需后续更新以贴合当前 Obsidian CLI

### codex-agent
- **Target Path**: `skills/core/codex-agent/`
- **Status**: `verification-needed`
- **Notes**: 需确认是否已在库中
- **Phase**: Phase 4

---

## Archive

### feishu-work-archive
- **Path**: `archive/feishu-work-archive/`
- **Status**: `archive`
- **Reason**: 已废弃，不再维护

---

## Status Legend

- `stable`: 生产可用，无已知问题
- `active`: 活跃开发中
- `needs-refresh`: 功能可用但需更新
- `under-review`: 评估中，未来方向待定
- `planned`: 计划创建
- `migration-pending`: 等待从外部迁入
- `verification-needed`: 需确认状态
- `archive`: 已废弃

---

## Maintenance Notes

- 本文档应在每次 skill 状态变更时更新
- 新增 skill 必须在此登记
- 废弃 skill 移至 Archive 区
