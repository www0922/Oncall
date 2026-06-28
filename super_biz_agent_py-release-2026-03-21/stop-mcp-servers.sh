#!/bin/bash
# 停止 MCP 服务脚本

echo "=========================================="
echo "停止 MCP 服务"
echo "=========================================="

# 查找并停止 CLS Server
CLS_PIDS=$(pgrep -f "cls_server.py")
if [ -n "$CLS_PIDS" ]; then
    echo "停止 CLS MCP Server..."
    kill $CLS_PIDS 2>/dev/null
    echo "✅ CLS Server 已停止"
else
    echo "ℹ️  CLS Server 未运行"
fi

# 查找并停止 Monitor Server
MONITOR_PIDS=$(pgrep -f "monitor_server.py")
if [ -n "$MONITOR_PIDS" ]; then
    echo "停止 Monitor MCP Server..."
    kill $MONITOR_PIDS 2>/dev/null
    echo "✅ Monitor Server 已停止"
else
    echo "ℹ️  Monitor Server 未运行"
fi

echo ""
echo "=========================================="
echo "MCP 服务已停止"
echo "=========================================="
