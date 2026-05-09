#!/usr/bin/env bash
# AutoDev 安装脚本 — 在已克隆的仓库目录下运行
# 用法: git clone ... && cd autodev && bash install.sh

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SKILL_DIR="${HOME}/.config/opencode/skills/autodev"
AGENTS_DIR="${HOME}/.config/opencode/agents"
COMMANDS_DIR="${HOME}/.config/opencode/commands"
CONFIG_FILE="${HOME}/.config/opencode/opencode.json"

echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}  AutoDev 安装脚本${NC}"
echo -e "${BLUE}==================================${NC}"
echo ""

# 1. 安装 Skill
echo -e "${GREEN}[1/4]${NC} 安装 Skill 文件到 ${SKILL_DIR}..."
mkdir -p "${SKILL_DIR}"/{config,agents,scripts}
cp -r "${SCRIPT_DIR}/skill/"* "${SKILL_DIR}/"
echo "  ✅ Skill 已安装"

# 2. 安装 Subagent 定义
echo -e "${GREEN}[2/4]${NC} 安装 Subagent 定义到 ${AGENTS_DIR}..."
mkdir -p "${AGENTS_DIR}"
cp -r "${SCRIPT_DIR}/subagents/"* "${AGENTS_DIR}/"
echo "  ✅ Subagent 已安装"

# 3. 安装 Slash Command
echo -e "${GREEN}[3/4]${NC} 安装 Slash Command 到 ${COMMANDS_DIR}..."
mkdir -p "${COMMANDS_DIR}"
cp -r "${SCRIPT_DIR}/command/"* "${COMMANDS_DIR}/"
echo "  ✅ Command 已安装"

# 4. 注册 Skill 路径
echo -e "${GREEN}[4/4]${NC} 注册 Skill 路径到 ${CONFIG_FILE}..."

if [ ! -f "${CONFIG_FILE}" ]; then
    echo '{"$schema":"https://opencode.ai/config.json","skills":{"paths":["~/.config/opencode/skills/autodev"]}}' > "${CONFIG_FILE}"
    echo "  ✅ 已创建 opencode.json"
else
    if grep -q 'autodev' "${CONFIG_FILE}"; then
        echo "  ⏭  autodev 路径已存在，跳过"
    else
        echo -e "  ${YELLOW}⚠ 请手动在 opencode.json 的顶层 JSON 中添加：${NC}"
        echo '    "skills": { "paths": ["~/.config/opencode/skills/autodev"] }'
    fi
fi

# 运行验证
echo ""
echo -e "${BLUE}==================================${NC}"
echo -e "${BLUE}  运行验证脚本${NC}"
echo -e "${BLUE}==================================${NC}"
echo ""

if bash "${SKILL_DIR}/scripts/validate.sh"; then
    echo ""
    echo -e "${GREEN}==================================${NC}"
    echo -e "${GREEN}  🎉 AutoDev 安装完成！${NC}"
    echo -e "${GREEN}==================================${NC}"
    echo ""
    echo "使用方法:"
    echo "  1. 重启 OpenCode"
    echo "  2. 输入 /autodev <你的想法>"
    echo ""
    echo "自定义模型: 编辑 ~/.config/opencode/agents/autodev-*.md"
    echo ""
else
    echo ""
    echo -e "${YELLOW}⚠ 验证未完全通过，请检查上述错误${NC}"
    exit 1
fi
