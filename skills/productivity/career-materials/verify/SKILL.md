---
name: verify
description: 检查职业材料完备度和一致性。通常由 career-materials 统一入口路由进入，验证 timeline、experience、resume、outputs 及 SSOT 分层是否一致。
---

# 材料完备度检查

执行以下检查：

## 1. 工作经历一致性

- 读取 `materials/timeline.md` 中列出的所有公司
- 检查每个公司在 `materials/experience/` 下是否有对应目录
- 列出缺失的公司目录

## 2. 简历证据支撑

- 读取 `materials/resume/general-resume.md` 和 `materials/resume/base-resume.md`
- 提取简历中提到的具体项目和成果
- 检查这些项目在 `materials/experience/{company}/` 下是否有详细材料支撑
- 列出缺少证据的项目

## 3. 缺失字段检查

根据 `materials/timeline.md` 中的"待补字段"部分，检查：
- EY：任职时间、所在城市、所属条线、核心客户、代表成果
- ottno：任职时间、汇报对象、负责范围、团队管理、奖项晋升

列出每个字段的当前状态（已有/缺失）。

## 4. 输出格式

以清晰的分段格式输出：
- ✓ 已完成的项
- ✗ 缺失的项
- ⚠ 部分完成的项

最后给出优先级建议：哪些缺失项对求职最关键。
