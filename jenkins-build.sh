#!/bin/bash

# Jenkins构建脚本 - BitRadeX API自动化测试
# 用于在Jenkins自由风格项目中执行

set -e

echo "=========================================="
echo "BitRadeX API自动化测试 - Jenkins构建"
echo "=========================================="

# 环境变量设置（可在Jenkins中配置）
export TEST_ENV=${TEST_ENV:-bitradex_test}
export TEST_PATH=${TEST_PATH:-tests}
export INCLUDE_TAGS=${INCLUDE_TAGS:-""}
export EXCLUDE_TAGS=${EXCLUDE_TAGS:-""}

echo "构建参数:"
echo "- 测试环境: $TEST_ENV"
echo "- 测试路径: $TEST_PATH"
echo "- 包含标签: $INCLUDE_TAGS"
echo "- 排除标签: $EXCLUDE_TAGS"
echo "- 工作目录: $(pwd)"
echo "- Python版本: $(python3 --version)"

# 1. 清理旧的虚拟环境
echo "清理环境..."
rm -rf venv || true

# 2. 创建Python虚拟环境
echo "创建Python虚拟环境..."
python3 -m venv venv

# 3. 激活虚拟环境
echo "激活虚拟环境..."
source venv/bin/activate

# 4. 升级pip
echo "升级pip..."
pip install --upgrade pip

# 5. 安装依赖
echo "安装项目依赖..."
pip install -r requirements.txt

# 6. 验证安装
echo "验证Robot Framework安装..."
robot --version
echo "验证requests库..."
python -c "import requests; print(f'requests version: {requests.__version__}')"

# 7. 验证测试文件语法
echo "验证测试文件语法..."
robot --dryrun $TEST_PATH

# 8. 构建测试命令
echo "构建测试命令..."
TEST_COMMAND="./scripts/run_test_with_reports.sh -e $TEST_ENV -p $TEST_PATH"

if [ ! -z "$INCLUDE_TAGS" ]; then
    TEST_COMMAND="$TEST_COMMAND -i $INCLUDE_TAGS"
fi

if [ ! -z "$EXCLUDE_TAGS" ]; then
    TEST_COMMAND="$TEST_COMMAND -x $EXCLUDE_TAGS"
fi

echo "执行命令: $TEST_COMMAND"

# 9. 执行测试
echo "开始执行API自动化测试..."
$TEST_COMMAND

# 10. 检查测试结果
echo "检查测试结果..."
LATEST_REPORT=$(ls -t reports/ | head -1)
if [ ! -z "$LATEST_REPORT" ]; then
    echo "最新测试报告: reports/$LATEST_REPORT"
    
    # 显示测试统计
    if [ -f "reports/$LATEST_REPORT/output.xml" ]; then
        echo "测试统计信息:"
        grep -o 'tests="[0-9]*"' "reports/$LATEST_REPORT/output.xml" | head -1
        grep -o 'failures="[0-9]*"' "reports/$LATEST_REPORT/output.xml" | head -1
        grep -o 'skipped="[0-9]*"' "reports/$LATEST_REPORT/output.xml" | head -1
    fi
    
    # 设置Jenkins环境变量（供后续步骤使用）
    echo "LATEST_REPORT_DIR=reports/$LATEST_REPORT" > jenkins.properties
    echo "TEST_REPORT_HTML=reports/$LATEST_REPORT/report.html" >> jenkins.properties
    echo "TEST_LOG_HTML=reports/$LATEST_REPORT/log.html" >> jenkins.properties
    echo "TEST_OUTPUT_XML=reports/$LATEST_REPORT/output.xml" >> jenkins.properties
else
    echo "错误: 未找到测试报告目录"
    exit 1
fi

echo "=========================================="
echo "构建完成!"
echo "=========================================="