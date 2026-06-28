#!/bin/bash
# 启动 MCP 服务脚本

echo "=========================================="
echo "启动 MCP 服务"
echo "=========================================="

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# 激活虚拟环境
if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
    echo "✅ 虚拟环境已激活"
else
    echo "❌ 未找到虚拟环境，请先运行: uv venv && uv pip install -e ."
    exit 1
fi

# 启动 CLS MCP Server (端口 8003)
echo "启动 CLS MCP Server (端口 8003)..."
nohup python mcp_servers/cls_server.py > logs/mcp_cls.log 2>&1 &
CLS_PID=$!
echo "CLS Server PID: $CLS_PID"

# 启动 Monitor MCP Server (端口 8004)
echo "启动 Monitor MCP Server (端口 8004)..."
nohup python mcp_servers/monitor_server.py > logs/mcp_monitor.log 2>&1 &
MONITOR_PID=$!
echo "Monitor Server PID: $MONITOR_PID"

# 等待服务启动
echo "等待服务启动..."
sleep 3

# 检查服务状态
echo ""
echo "=========================================="
echo "MCP 服务状态检查"
echo "=========================================="

# 检查 CLS Server
if curl -s http://localhost:8003/mcp > /dev/null 2>&1; then
    echo "✅ CLS MCP Server (8003) - 运行中"
else
    echo "❌ CLS MCP Server (8003) - 启动失败，请查看日志: logs/mcp_cls.log"
fi

# 检查 Monitor Server
if curl -s http://localhost:8004/mcp > /dev/null 2>&1; then
    echo "✅ Monitor MCP Server (8004) - 运行中"
else
    echo "❌ Monitor MCP Server (8004) - 启动失败，请查看日志: logs/mcp_monitor.log"
fi

echo ""
echo "=========================================="
echo "日志文件位置"
echo "=========================================="
echo "CLS Server:     logs/mcp_cls.log"
echo "Monitor Server:  logs/mcp_monitor.log"
echo ""
echo "如需停止服务，运行: ./stop-mcp-servers.sh"
