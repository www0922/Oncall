"""LLM 工厂类

使用 langchain_qwq 的 ChatQwen 原生集成调用阿里云 DashScope
"""

from langchain_qwq import ChatQwen
from app.config import config


class LLMFactory:
    """LLM 工厂类 - 使用 ChatQwen 原生集成"""

    @staticmethod
    def create_chat_model(
        model: str | None = None,
        temperature: float = 0.7,
        streaming: bool = True,
    ) -> ChatQwen:
        """创建 ChatQwen 实例

        Args:
            model: 模型名称，默认使用 config.rag_model
            temperature: 温度参数
            streaming: 是否启用流式输出

        Returns:
            ChatQwen: LLM 实例
        """
        return ChatQwen(
            model=model or config.rag_model,
            api_key=config.dashscope_api_key,
            temperature=temperature,
            streaming=streaming,
        )


# 全局 LLM 工厂实例
llm_factory = LLMFactory()
