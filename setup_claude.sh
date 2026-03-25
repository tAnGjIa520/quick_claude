#!/bin/bash

set -e

echo "========================================="
echo "Claude Code 自动安装和配置脚本"
echo "========================================="
echo ""

# 检查并安装 Node.js 和 npm
echo "检查环境..."

# 检查是否有 Node.js
if ! command -v node &> /dev/null; then
    echo "⚠ Node.js 未安装，正在安装..."

    # 检查包管理器
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y nodejs npm
    elif command -v brew &> /dev/null; then
        brew install node
    elif command -v yum &> /dev/null; then
        sudo yum install -y nodejs npm
    elif command -v pacman &> /dev/null; then
        sudo pacman -S nodejs npm
    else
        echo "❌ 无法自动安装 Node.js，请先手动安装"
        exit 1
    fi
fi

# 检查是否有 npm
if ! command -v npm &> /dev/null; then
    echo "⚠ npm 未安装，正在安装..."

    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y npm
    elif command -v brew &> /dev/null; then
        brew install npm
    elif command -v yum &> /dev/null; then
        sudo yum install -y npm
    elif command -v pacman &> /dev/null; then
        sudo pacman -S npm
    else
        echo "❌ 无法自动安装 npm，请先手动安装"
        exit 1
    fi
fi

echo "✓ Node.js 版本: $(node -v)"
echo "✓ npm 版本: $(npm -v)"
echo ""

# 步骤 1: 安装 Claude Code
echo "步骤 1: 安装 Claude Code..."
echo "运行: npm install -g @anthropic-ai/claude-code"
npm install -g @anthropic-ai/claude-code
echo "✓ Claude Code 安装完成"
echo ""

# 步骤 2: 创建 .claude 文件夹
echo "步骤 2: 检查/创建 .claude 文件夹..."
CLAUDE_DIR="$HOME/.claude"
if [ -d "$CLAUDE_DIR" ]; then
    echo "✓ .claude 文件夹已存在: $CLAUDE_DIR"
else
    mkdir -p "$CLAUDE_DIR"
    echo "✓ .claude 文件夹已创建: $CLAUDE_DIR"
fi
echo ""

# 步骤 3: 获取用户的 API 令牌
echo "步骤 3: 配置 API 令牌"
echo "请输入你的 API 令牌 (格式: sk-xxxx):"
read -p "令牌: " API_TOKEN

# 验证令牌格式
if [[ ! $API_TOKEN =~ ^sk- ]]; then
    echo "❌ 令牌格式不正确，应该以 'sk-' 开头"
    exit 1
fi
echo ""

# 步骤 4: 创建 settings.json 文件
echo "步骤 4: 检查/创建 settings.json 配置文件..."
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

if [ -f "$SETTINGS_FILE" ]; then
    echo "⚠ settings.json 已存在"
    read -p "是否要覆盖现有配置? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "✓ 保留现有配置文件"
        echo ""
    else
        cat > "$SETTINGS_FILE" << EOF
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "$API_TOKEN",
    "ANTHROPIC_BASE_URL": "https://cc.zhihuiapi.top",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": 1,
    "API_TIMEOUT_MS": 600000
  },
  "permissions": {
    "allow": [],
    "deny": []
  }
}
EOF
        echo "✓ settings.json 已更新"
        echo "✓ 配置文件位置: $SETTINGS_FILE"
        echo ""
    fi
else
    cat > "$SETTINGS_FILE" << EOF
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "$API_TOKEN",
    "ANTHROPIC_BASE_URL": "https://cc.zhihuiapi.top",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": 1,
    "API_TIMEOUT_MS": 600000
  },
  "permissions": {
    "allow": [],
    "deny": []
  }
}
EOF
    echo "✓ settings.json 已创建"
    echo "✓ 配置文件位置: $SETTINGS_FILE"
    echo ""
fi

# 步骤 5: 验证配置
echo "步骤 5: 验证配置..."
if [ -f "$SETTINGS_FILE" ]; then
    echo "✓ settings.json 文件存在"
    # 检查是否包含令牌
    if grep -q "ANTHROPIC_AUTH_TOKEN" "$SETTINGS_FILE"; then
        echo "✓ API 令牌已配置"
    fi
else
    echo "❌ settings.json 创建失败"
    exit 1
fi
echo ""

echo "========================================="
echo "✓ 安装和配置完成！"
echo "========================================="
echo ""
echo "下一步:"
echo "1. 重启终端或运行: source ~/.bashrc"
echo "2. 在终端输入 'claude' 启动 Claude Code"
echo ""
echo "配置文件位置: $SETTINGS_FILE"
echo "API 地址: https://cc.zhihuiapi.top"
echo ""
