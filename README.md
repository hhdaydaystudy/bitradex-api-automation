# BitRadeX API 自动化测试框架

## 📋 项目简介

BitRadeX API 自动化测试框架是一个基于 Robot Framework 的 API 测试解决方案，专门用于 BitRadeX 交易平台的 API 接口测试。

## 🏗️ 项目结构

```
bitradex-api-automation/
├── .gitignore                      # Git 忽略文件配置
├── .vscode/                        # VS Code 配置
├── Makefile                        # 构建和测试命令
├── README.md                       # 项目文档
├── requirements.txt                # Python 依赖包
├── docs/                          # 项目文档目录
├── reports/                       # 测试报告输出目录
│   └── bitradex_test_YYYYMMDD_HHMMSS/  # 带时间戳的报告目录
├── scripts/                       # 脚本文件
│   └── run_test_with_reports.sh   # 主要测试运行脚本
├── src/                          # 源代码目录
│   └── bitradex_automation/      # 自动化测试核心代码
│       ├── config/               # 配置文件
│       └── keywords/             # 关键字库
└── tests/                        # 测试用例目录
    ├── __init__.py
    └── api/                      # API 测试用例
        ├── __init__.py
        ├── test_bitradex_api.robot      # 主要 API 测试
        └── test_market_top_symbol.robot # 热门市场排行榜测试
```

## 🚀 快速开始

### 1. 环境准备

确保您的系统已安装：
- Python 3.7+
- pip

### 2. 安装依赖

```bash
# 安装项目依赖
make install

# 或者直接使用 pip
pip install -r requirements.txt
```

### 3. 运行测试

#### 使用 Make 命令（推荐）

```bash
# 运行所有测试（默认使用 bitradex_test 环境）
make test

# 运行 API 测试
make test-api

# 查看可用命令
make help
```

> **注意**: Make 命令默认使用 `bitradex_test` 环境。如需使用其他环境（如生产环境），请使用下面的脚本命令。

#### 使用脚本直接运行

```bash
# 运行默认测试环境（bitradex_test）
./scripts/run_test_with_reports.sh

# 指定测试环境运行
./scripts/run_test_with_reports.sh -e bitradex_test

# 运行生产环境测试（线上环境）
./scripts/run_test_with_reports.sh -e prod

# 运行通用测试环境
./scripts/run_test_with_reports.sh -e test

# 运行特定标签的测试
./scripts/run_test_with_reports.sh -i smoke

# 运行生产环境的特定标签测试
./scripts/run_test_with_reports.sh -e prod -i market

# 排除某些标签的测试
./scripts/run_test_with_reports.sh -e prod -x slow

# 查看帮助信息
./scripts/run_test_with_reports.sh -h
```

## 🧪 测试用例

### 当前包含的测试用例：

1. **获取24小时行情数据** (`test_bitradex_api.robot`)
   - 测试 24 小时市场行情数据接口
   - 验证响应格式和数据完整性

2. **获取热门市场排行榜** (`test_market_top_symbol.robot`)
   - 简化版本：使用默认请求头
   - 完整版本：使用完整的请求头配置
   - 验证热门市场数据接口

### 测试标签：

- `spot`: 现货交易相关测试
- `market`: 市场数据相关测试

## ⚙️ 配置说明

### 环境配置

测试框架支持多环境配置：
- `bitradex_test`: BitRadeX 测试环境（默认）
- `prod`: 生产环境（线上环境）
- `test`: 通用测试环境

环境配置文件位于 `src/bitradex_automation/config/environments.yaml`

#### 线上环境使用注意事项

⚠️ **重要提醒**：在生产环境运行测试时请特别注意：

1. **数据安全**: 确保测试不会影响生产数据
2. **API 限制**: 注意生产环境的 API 调用频率限制
3. **权限控制**: 使用只读权限的 API 密钥
4. **测试范围**: 建议只运行非破坏性的查询类测试

```bash
# 推荐的生产环境测试命令
./scripts/run_test_with_reports.sh -e prod -i market -x destructive
```

### 自定义配置

您可以通过以下方式自定义配置：
1. 修改环境配置文件
2. 在测试用例中添加自定义请求头
3. 使用命令行参数指定测试环境

## 📊 测试报告

测试执行后会在 `reports/` 目录下生成详细的测试报告：

- `report.html`: 测试结果概览报告
- `log.html`: 详细的测试执行日志
- `output.xml`: XML 格式的测试结果

### 查看报告

在 macOS 上，可以使用以下命令快速打开报告：

```bash
open reports/bitradex_test_YYYYMMDD_HHMMSS/report.html
```

## 🛠️ 开发指南

### 添加新的测试用例

1. 在 `tests/api/` 目录下创建新的 `.robot` 文件
2. 使用现有的关键字库和配置
3. 添加适当的标签和文档
4. 运行测试验证功能

### 示例测试用例结构：

```robot
*** Settings ***
Documentation    测试用例描述
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      设置测试环境    bitradex_test

*** Test Cases ***
测试用例名称
    [Documentation]    测试用例详细描述
    [Tags]    spot    market
    
    # 测试步骤
    发送GET请求    /api/endpoint    params=${params}
    验证响应成功
    验证响应包含字段    data
```

## 🔧 维护命令

```bash
# 清理测试报告和缓存
make clean

# 代码格式化
make format

# 语法检查
make lint
```

## 📝 注意事项

1. **环境变量**: 确保测试环境的 API 地址和认证信息正确配置
2. **网络连接**: 测试需要能够访问 BitRadeX API 服务
3. **依赖版本**: 建议使用 requirements.txt 中指定的依赖版本
4. **报告存储**: 测试报告会累积存储，定期清理 `reports/` 目录

## 🤝 贡献指南

1. Fork 项目
2. 创建功能分支
3. 提交更改
4. 创建 Pull Request

## 📄 许可证

本项目采用 MIT 许可证。

## 📞 联系方式

如有问题或建议，请联系项目维护者。

---

**最后更新**: 2024-10-28