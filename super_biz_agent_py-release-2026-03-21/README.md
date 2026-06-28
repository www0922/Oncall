# SuperBizAgent

> 企业级智能对话和运维助手，支持 RAG 知识库问答和 AIOps 智能诊断

[![Python](https://img.shields.io/badge/Python-3.11+-blue.svg)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.109+-green.svg)](https://fastapi.tiangolo.com/)
[![LangChain](https://img.shields.io/badge/LangChain-latest-orange.svg)](https://www.langchain.com/)

---

## 📖 项目介绍

SuperBizAgent 是一个基于大语言模型的企业级智能运维助手系统。它通过 RAG（检索增强生成）技术实现知识库问答，并基于 Plan-Execute-Replan 模式实现自动故障诊断和根因分析。

**核心能力：**

- 🤖 **智能对话** — 基于 LangChain Agent 的多轮对话，支持工具调用和流式输出
- 📚 **RAG 问答** — 向量检索增强生成，支持文档上传、自动向量化、知识库管理
- 🔧 **AIOps 诊断** — 自动制定诊断计划 → 逐步执行 → 动态调整 → 生成告警分析报告
- 🌐 **Web 界面** — 现代化前端，支持普通对话 / 流式对话 / AIOps 诊断三种模式
- 🔌 **MCP 工具** — 通过 Model Context Protocol 接入日志查询和监控数据服务

---

## 🛠️ 技术栈

| 层级 | 技术 | 说明 |
|------|------|------|
| **Web 框架** | FastAPI | 异步高性能 Web 框架 |
| **AI 框架** | LangChain + LangGraph | Agent 编排和状态图工作流 |
| **LLM** | 阿里云 DashScope（通义千问 qwen-max） | 大语言模型，通过 `langchain_qwq` 原生集成 |
| **Embedding** | text-embedding-v4 | 1024 维向量嵌入 |
| **向量数据库** | Milvus | 高性能向量检索，Docker 部署 |
| **工具协议** | MCP（Model Context Protocol） | 标准化工具调用协议 |
| **前端** | 原生 HTML / JS / CSS | 纯静态，无框架依赖 |
| **日志** | Loguru | 结构化日志 |
| **包管理** | uv | 快速 Python 包管理器 |

---

## 📁 项目结构

```
super_biz_agent_py/
│
├── app/                                         # 应用核心
│   ├── main.py                                  # FastAPI 应用入口，路由注册、生命周期管理
│   ├── config.py                                # 配置管理，从 .env 加载环境变量
│   │
│   ├── api/                                     # API 路由层
│   │   ├── chat.py                              # 对话接口（普通对话 / 流式对话 / 会话管理）
│   │   ├── aiops.py                             # AIOps 诊断接口（SSE 流式输出）
│   │   ├── file.py                              # 文件上传接口（文档 → 向量化 → 入库）
│   │   └── health.py                            # 健康检查（服务状态 + Milvus 连接）
│   │
│   ├── services/                                # 业务服务层
│   │   ├── rag_agent_service.py                 # RAG Agent 对话服务（LangGraph + ChatQwen）
│   │   ├── aiops_service.py                     # AIOps 诊断服务（Plan-Execute-Replan 工作流）
│   │   ├── vector_store_manager.py              # 向量存储管理器（Milvus 封装）
│   │   ├── vector_embedding_service.py          # 向量 Embedding 服务（DashScope API）
│   │   ├── vector_index_service.py              # 向量索引服务（文档 → 向量入库）
│   │   └── document_splitter_service.py         # 文档分割服务（分块 + 重叠）
│   │
│   ├── agent/                                   # Agent 模块
│   │   ├── mcp_client.py                        # MCP 客户端（全局单例 + 重试拦截器）
│   │   └── aiops/                               # AIOps 核心引擎
│   │       ├── state.py                         # 状态定义（PlanExecuteState）
│   │       ├── planner.py                       # 计划制定器（查知识库 → 生成诊断步骤）
│   │       ├── executor.py                      # 步骤执行器（调用工具 → 返回结果）
│   │       ├── replanner.py                     # 重规划器（评估 → 继续/调整/生成报告）
│   │       └── utils.py                         # 工具函数
│   │
│   ├── models/                                  # 数据模型层（Pydantic）
│   │   ├── request.py                           # 请求模型（ChatRequest、ClearRequest）
│   │   ├── response.py                          # 响应模型（SessionInfoResponse、ApiResponse）
│   │   └── aiops.py                             # AIOps 请求模型（AIOpsRequest）
│   │
│   ├── tools/                                   # Agent 工具集
│   │   ├── __init__.py                          # get_all_tools() — 统一获取本地 + MCP 工具
│   │   ├── knowledge_tool.py                    # 知识库检索工具（Milvus 向量搜索）
│   │   └── time_tool.py                         # 时间工具
│   │
│   ├── core/                                    # 核心组件
│   │   ├── llm_factory.py                       # LLM 工厂（ChatQwen 实例创建）
│   │   └── milvus_client.py                     # Milvus 客户端管理器（连接 + Collection 管理）
│   │
│   └── utils/                                   # 工具类
│       └── logger.py                            # Loguru 日志配置
│
├── mcp_servers/                                 # MCP 工具服务
│   ├── cls_server.py                            # CLS 日志查询服务（端口 8003）
│   └── monitor_server.py                        # 监控数据查询服务（端口 8004）
│
├── static/                                      # Web 前端（纯静态）
│   ├── index.html                               # 主页面
│   ├── app.js                                   # 前端逻辑（SSE 流式处理）
│   └── styles.css                               # 样式表
│
├── aiops-docs/                                  # 运维知识库（Markdown 文档）
│   ├── cpu_high_usage.md                        # CPU 使用率过高
│   ├── memory_high_usage.md                     # 内存使用率过高
│   ├── disk_high_usage.md                       # 磁盘使用率过高
│   ├── service_unavailable.md                   # 服务不可用
│   └── slow_response.md                         # 响应缓慢
│
├── .env                                         # 环境变量配置（API Key、端口等）
├── Makefile                                     # 项目管理命令集
├── pyproject.toml                               # 项目配置 + 依赖声明
├── vector-database.yml                          # Milvus Docker Compose 配置
├── start-mcp-servers.sh                         # MCP 服务启动脚本
└── stop-mcp-servers.sh                          # MCP 服务停止脚本
```

---

## 🚀 Ubuntu 完整部署指南

### 1. 环境准备

```bash
# 安装 Python 3.11+
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3-pip

# 安装 Docker 和 Docker Compose
sudo apt install -y docker.io docker-compose-plugin
sudo systemctl start docker
sudo systemctl enable docker

# 将当前用户加入 docker 组（免 sudo）
sudo usermod -aG docker $USER
# 重新登录终端生效，或临时使用 sudo
```

### 2. 项目初始化

```bash
# 进入项目目录
cd /home/user/Oncall/super_biz_agent_py-release-2026-03-21

# 创建并激活虚拟环境
python3.11 -m venv .venv
source .venv/bin/activate

# 安装 uv 包管理器
pip install uv

# 安装项目依赖
uv sync
```

### 3. 配置环境变量

```bash
# 编辑 .env 文件，填入你的 DashScope API Key
vim .env
```

**必须修改的配置：**

```bash
# 阿里云 DashScope API Key（必填）
# 获取地址：https://dashscope.aliyun.com/
DASHSCOPE_API_KEY=your-api-key-here

# API Base（国内用户建议保留，默认走新加坡节点）
DASHSCOPE_API_BASE=https://dashscope.aliyuncs.com/compatible-mode/v1
```

### 4. 启动 Milvus 向量数据库

```bash
# 启动 Milvus（etcd + MinIO + Milvus + Attu）
docker compose -f vector-database.yml up -d

# 等待服务就绪（约 30-60 秒）
docker compose -f vector-database.yml ps

# 验证 Milvus 可用
curl -s http://localhost:9091/healthz
```

启动后的服务：

| 服务 | 地址 | 说明 |
|------|------|------|
| Milvus | localhost:19530 | 向量数据库 |
| Attu | http://localhost:8000 | Milvus 可视化管理界面 |
| MinIO | http://localhost:9001 | 对象存储（MinIO 管理界面） |

### 5. 启动 MCP 工具服务

```bash
# 启动 CLS 日志服务（端口 8003）和监控服务（端口 8004）
./start-mcp-servers.sh

# 验证 MCP 服务状态
make status-mcp
```

### 6. 启动 FastAPI 应用

```bash
# 方式一：使用 Makefile（后台启动）
make start

# 方式二：直接启动（前台，适合开发调试）
source .venv/bin/activate
python -m uvicorn app.main:app --host 0.0.0.0 --port 9900 --reload
```

### 7. 上传知识库文档

```bash
# 上传 aiops-docs 目录下的所有 Markdown 文档到 Milvus
make upload
```

### 8. 验证服务

```bash
# 健康检查
curl http://localhost:9900/health

# 测试对话
curl -X POST "http://localhost:9900/api/chat" \
  -H "Content-Type: application/json" \
  -d '{"Id":"test","Question":"你好"}'
```

### 一键启动（首次）

```bash
# 自动执行：Docker 启动 → 等待就绪 → 启动服务 → 上传文档
make init
```

---

## 🌐 访问地址

| 服务 | 地址 | 说明 |
|------|------|------|
| **Web 界面** | http://localhost:9900 | 主页面 |
| **API 文档** | http://localhost:9900/docs | Swagger UI |
| **Attu** | http://localhost:8000 | Milvus 管理界面 |
| **MinIO** | http://localhost:9001 | 对象存储管理 |

---

## 📡 API 接口

| 功能 | 方法 | 路径 | 说明 |
|------|------|------|------|
| 普通对话 | POST | `/api/chat` | 一次性返回完整回答 |
| 流式对话 | POST | `/api/chat_stream` | SSE 流式输出 |
| AIOps 诊断 | POST | `/api/aiops` | 自动故障诊断（SSE 流式） |
| 文件上传 | POST | `/api/upload` | 上传文档到知识库 |
| 清空会话 | POST | `/api/chat/clear` | 清空指定会话历史 |
| 会话查询 | GET | `/api/chat/session/{id}` | 查询会话历史 |
| 健康检查 | GET | `/health` | 服务和数据库状态 |

### 使用示例

```bash
# 普通对话
curl -X POST "http://localhost:9900/api/chat" \
  -H "Content-Type: application/json" \
  -d '{"Id":"session-123","Question":"什么是向量数据库？"}'

# 流式对话
curl -X POST "http://localhost:9900/api/chat_stream" \
  -H "Content-Type: application/json" \
  -d '{"Id":"session-123","Question":"你好"}' \
  --no-buffer

# AIOps 诊断
curl -X POST "http://localhost:9900/api/aiops" \
  -H "Content-Type: application/json" \
  -d '{"session_id":"session-123"}' \
  --no-buffer
```

---

## ⚙️ 配置说明

所有配置通过 `.env` 文件管理：

```bash
# ========== 应用配置 ==========
APP_NAME=SuperBizAgent           # 应用名称
DEBUG=True                       # 调试模式
HOST=0.0.0.0                     # 监听地址
PORT=9900                        # 监听端口

# ========== DashScope 配置 ==========
DASHSCOPE_API_KEY=your-key       # API Key（必填）
DASHSCOPE_API_BASE=https://dashscope.aliyuncs.com/compatible-mode/v1
DASHSCOPE_MODEL=qwen-max         # 对话模型
DASHSCOPE_EMBEDDING_MODEL=text-embedding-v4  # 向量模型

# ========== Milvus 配置 ==========
MILVUS_HOST=localhost            # Milvus 地址
MILVUS_PORT=19530                # Milvus 端口
MILVUS_COLLECTION_NAME=biz       # Collection 名称

# ========== RAG 配置 ==========
RAG_TOP_K=3                      # 检索返回条数
RAG_MODEL=qwen-max               # RAG 使用的模型
CHUNK_MAX_SIZE=800               # 文档分块大小
CHUNK_OVERLAP=100                # 分块重叠长度

# ========== MCP 服务配置 ==========
MCP_CLS_URL=http://localhost:8003/mcp       # CLS 日志服务
MCP_MONITOR_URL=http://localhost:8004/mcp   # 监控数据服务
```

---

## 🔧 常用命令

```bash
# ========== 服务管理 ==========
make init              # 一键初始化（首次使用）
make start             # 启动所有服务（MCP + FastAPI）
make stop              # 停止所有服务
make restart           # 重启所有服务
make check             # 检查 FastAPI 服务状态
make status-mcp        # 查看 MCP 服务状态

# ========== Docker 管理 ==========
make up                # 启动 Milvus 容器
make down              # 停止 Milvus 容器
make status            # 查看容器状态

# ========== 文档管理 ==========
make upload            # 上传 aiops-docs 目录下的文档
make list-docs         # 列出可上传的文档

# ========== 依赖管理 ==========
make install           # 安装生产依赖
make install-dev       # 安装开发依赖
make sync              # 同步依赖

# ========== 代码质量 ==========
make format            # 格式化代码
make lint              # 代码检查

# ========== 日志 ==========
make logs              # 查看服务日志
```

---

## 🎯 AIOps 诊断流程

```
用户触发诊断
    │
    ▼
┌─────────┐    查询知识库获取经验    ┌──────────┐
│ Planner │ ──────────────────────→ │ 制定 4-6 │
│         │                         │ 步诊断计划 │
└────┬────┘                         └──────────┘
     │
     ▼
┌──────────┐    调用 MCP 工具       ┌──────────┐
│ Executor │ ─────────────────────→ │ 执行当前  │
│          │    (日志/监控)          │ 诊断步骤  │
└────┬─────┘                        └──────────┘
     │
     ▼
┌───────────┐    评估执行结果        ┌───────────────┐
│ Replanner │ ────────────────────→ │ continue      │ → 继续执行
│           │                       │ replan        │ → 调整计划
│           │                       │ respond       │ → 生成报告
└───────────┘                       └───────────────┘
     │
     ▼
┌──────────────────┐
│ 输出诊断报告      │
│ • 告警清单        │
│ • 根因分析        │
│ • 处理建议        │
│ • 风险评估        │
└──────────────────┘
```

---

## 🐛 常见问题

### Docker 权限问题

```bash
sudo usermod -aG docker $USER
# 重新登录后生效
```

### Milvus 连接失败

```bash
# 检查容器状态
docker compose -f vector-database.yml ps

# 重启 Milvus
docker compose -f vector-database.yml restart

# 查看日志
docker compose -f vector-database.yml logs standalone
```

### 端口被占用

```bash
# 查看占用端口的进程
lsof -i :9900   # FastAPI
lsof -i :8003   # CLS MCP
lsof -i :8004   # Monitor MCP

# 杀死进程
kill -9 <PID>
```

### MCP 服务连接失败

```bash
# 查看 MCP 服务状态
make status-mcp

# 重启 MCP 服务
make stop
make start
```

### 完全重置

```bash
make stop                           # 停止所有服务
make clean                          # 清理临时文件
docker compose -f vector-database.yml down -v  # 清理 Docker 数据
make init                           # 重新初始化
```

---

## 📚 参考资源

- [FastAPI 文档](https://fastapi.tiangolo.com/)
- [LangChain 文档](https://python.langchain.com/)
- [LangGraph Plan-Execute](https://langchain-ai.github.io/langgraph/tutorials/plan-and-execute/)
- [阿里云 DashScope](https://dashscope.aliyun.com/)
- [MCP 协议](https://modelcontextprotocol.io/)
- [Milvus 文档](https://milvus.io/docs)

---

## 📄 许可证

author: chief

MIT License
