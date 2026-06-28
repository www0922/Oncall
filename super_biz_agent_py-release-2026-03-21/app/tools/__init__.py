"""工具模块 - 供 Agent 调用的各种工具"""

from typing import List

from loguru import logger

from app.tools.knowledge_tool import retrieve_knowledge
from app.tools.time_tool import get_current_time


async def get_all_tools() -> List:
    """获取所有可用工具（本地 + MCP）

    统一封装本地工具和 MCP 工具的获取、合并、异常处理，
    避免在多个调用点重复相同的代码。

    Returns:
        List: 合并后的工具列表
    """
    local_tools = [retrieve_knowledge, get_current_time]

    mcp_tools: list = []
    try:
        from app.agent.mcp_client import get_mcp_client_with_retry

        mcp_client = await get_mcp_client_with_retry()
        mcp_tools = await mcp_client.get_tools()
        logger.info(f"成功加载 {len(mcp_tools)} 个 MCP 工具")
    except Exception as e:
        logger.warning(f"MCP 服务连接失败，将仅使用本地工具: {e}")

    return local_tools + mcp_tools


__all__ = [
    "retrieve_knowledge",
    "get_current_time",
    "get_all_tools",
]
