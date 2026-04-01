---
name: resume-version
description: 根据目标岗位类型（财务BP、战略财务等）生成定制版简历。通常由 career-materials 统一入口路由进入，负责 outputs 层的版本化输出。
---

# 简历版本生成

根据目标岗位类型生成定制版简历。

## 使用方法

`/resume-version <岗位类型>`

支持的岗位类型：
- `财务BP` 或 `FP&A` - 财务BP/FP&A/经营分析岗位
- `战略财务` - 战略财务/战略会计岗位

## 执行步骤

1. **读取策略文件**
   - 读取 `materials/resume/versioning-strategy.md`
   - 根据用户指定的岗位类型，找到对应版本的优先突出内容

2. **读取基础材料**
   - 读取 `materials/resume/base-resume.md` 或 `materials/resume/general-resume.md`
   - 读取 `materials/experience/ottno/core-projects.md` 和 `metrics.md`

3. **重排项目**
   - 按目标岗位的优先级重新排序项目条目
   - 突出该岗位最看重的能力和成果
   - 使用 versioning-strategy.md 中的项目条目模板格式

4. **生成输出**
   - 在 `materials/resume/` 目录下生成新文件
   - 文件名格式：`resume-{岗位类型}-{日期}.md`
   - 在文件开头注明：基于哪个版本、针对什么岗位、生成日期

5. **说明变化**
   - 列出与通用版本的主要差异
   - 说明为什么这样排序更适合目标岗位
