#!/usr/bin/env bash
# AutoDev 验证脚本 — 检查 Skill 文件完整性和配置正确性

set -e
SKILL_DIR="${HOME}/.config/opencode/skills/autodev"
PASS=0
FAIL=0

check() {
    local desc="$1"
    if eval "$2"; then
        echo "  ✅ $desc"
        PASS=$((PASS + 1))
    else
        echo "  ❌ $desc"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== AutoDev 结构检查 ==="
check "目录 agents/ 存在" "[ -d '$SKILL_DIR/agents' ]"
check "目录 config/ 存在" "[ -d '$SKILL_DIR/config' ]"
check "目录 scripts/ 存在" "[ -d '$SKILL_DIR/scripts' ]"

echo ""
echo "=== Agent Prompt 文件检查 ==="
for f in analyst designer architect developer tester qa-fixer reviewer; do
    file="$SKILL_DIR/agents/${f}.md"
    check "文件 agents/${f}.md 存在" "[ -f '$file' ]"
    check "  agents/${f}.md 包含角色定义" "grep -q '# 角色' '$file'"
    check "  agents/${f}.md 包含输入定义" "grep -q '## 输入' '$file'"
    check "  agents/${f}.md 包含行为准则" "grep -q '## 行为准则' '$file'"
done

echo ""
echo "=== Orchestrator SKILL.md 检查 ==="
check "SKILL.md 存在" "[ -f '$SKILL_DIR/SKILL.md' ]"
check "SKILL.md YAML frontmatter" "head -6 '$SKILL_DIR/SKILL.md' | grep -q '^---$'"
check "SKILL.md name 字段" "grep -q 'name:' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 包含初始化" "grep -q '初始化' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 包含主循环" "grep -q '主循环' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 包含门控逻辑" "grep -q 'gate' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 引用 Task 工具" "grep -q 'Task' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 引用 state.json" "grep -q 'state.json' '$SKILL_DIR/SKILL.md'"
check "SKILL.md 引用 pipeline.yaml" "grep -q 'pipeline.yaml' '$SKILL_DIR/SKILL.md'"

echo ""
echo "=== pipeline.yaml 检查 ==="
check "pipeline.yaml 存在" "[ -f '$SKILL_DIR/config/pipeline.yaml' ]"
check "pipeline.yaml 阶段数与 Agent 一致" "
    stages=\$(python3 -c \"
import yaml
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
print(len(d['pipeline']))
\" 2>/dev/null || echo 0)
    [ \"\$stages\" = \"7\" ]
"
check "pipeline.yaml 所有 Agent 文件存在" "
    python3 -c \"
import yaml, os
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
agents = [s['agent'] for s in d['pipeline']]
all_ok = True
for a in agents:
    path = f'$SKILL_DIR/agents/{a}.md'
    if not os.path.exists(path):
        print(f'MISSING: {path}')
        all_ok = False
if not all_ok:
    exit(1)
\" 2>/dev/null
"

echo ""
echo "=== 门控检查 ==="
check "confirm 门控节点数正确" "
    count=\$(python3 -c \"
import yaml
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
gates = [s['gate'] for s in d['pipeline']]
print(gates.count('confirm'))
\")
    [ \"\$count\" = \"1\" ]
"
check "done 门控节点数正确" "
    count=\$(python3 -c \"
import yaml
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
gates = [s['gate'] for s in d['pipeline']]
print(gates.count('done'))
\")
    [ \"\$count\" = \"1\" ]
"

echo ""
echo "=== retry 逻辑检查 ==="
check "test 阶段有 retry 配置" "
    python3 -c \"
import yaml
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
test = [s for s in d['pipeline'] if s['stage'] == 'test'][0]
assert 'retry' in test
assert test['retry']['max'] == 3
assert test['retry']['on_fail'] == 'fix'
\"
"
check "fix 阶段有 on_done: test" "
    python3 -c \"
import yaml
d = yaml.safe_load(open('$SKILL_DIR/config/pipeline.yaml'))
fix = [s for s in d['pipeline'] if s['stage'] == 'fix'][0]
assert fix.get('on_done') == 'test'
\"
"

echo ""
echo "=== 结果 ==="
echo "通过: $PASS | 失败: $FAIL"
if [ "$FAIL" -gt 0 ]; then
    echo "❌ 验证未通过"
    exit 1
else
    echo "✅ 全部验证通过"
fi
