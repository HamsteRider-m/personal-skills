# career-materials

这个仓库的统一入口 skill。用于任何职业材料库相关任务：导入原始材料、做结构化整理、更新项目经历、维护 SSOT 分层、生成定制简历、校验材料一致性。优先使用这个 skill，而不是记忆多个子 skill 名称。

## 触发条件

当用户提到以下任何场景时触发：
- 补充/添加/更新工作经历或项目材料
- 生成/制作/导出简历（任何岗位类型）
- 检查/验证材料完整性和一致性
- 查看材料库状态/概览
- 导入原始材料（简历、offer、评价等）

## 工作流程

根据用户输入识别场景并路由：

**补充材料** → 调用 `/add-experience`
**生成简历** → 调用 `/resume-version`
**验证材料** → 调用 `/verify`
**查看状态** → 显示材料库状态摘要
**其他** → 显示帮助菜单

## SSOT 数据分层

**Canonical 层**（修改发生在这里）
- materials/timeline.md
- materials/experience/{company}/
- materials/resume/base-resume.md

**Curated 层**（从 Canonical 派生）
- materials/experience/{company}/core-projects.md

**Outputs 层**（按需生成）
- materials/resume/resume-{type}.md

**外部工具**：nmem-cli（只读索引，非 SSOT）
