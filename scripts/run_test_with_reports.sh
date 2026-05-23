#!/bin/bash

# BitRadeX API自动化测试运行脚本
# 支持环境切换和报告目录管理

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印函数
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 显示帮助信息
show_help() {
    echo "BitRadeX API自动化测试运行脚本"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  -e, --env ENV          测试环境 (bitradex_test|prod|test) [默认: bitradex_test]"
    echo "  -p, --path PATH        测试用例路径 [默认: tests]"
    echo "  -i, --include TAGS     包含的标签"
    echo "  -x, --exclude TAGS     排除的标签"
    echo "  -h, --help             显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0                                    # 运行默认测试环境"
    echo "  $0 -e prod                           # 运行生产环境测试"
    echo "  $0 -e bitradex_test -i smoke        # 运行测试环境的smoke测试"
    echo "  $0 -e prod -x slow                  # 运行生产环境，排除slow标签"
    echo ""
    echo "报告输出:"
    echo "  所有测试报告将保存在 reports/ 目录下"
    echo "  每次运行都会创建带时间戳的独立文件夹"
    echo "  格式: reports/环境名_YYYYMMDD_HHMMSS/"
}

# 默认参数
ENV="bitradex_test"
PATH_ARG="tests"
INCLUDE_TAGS=""
EXCLUDE_TAGS=""

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -e|--env)
            ENV="$2"
            shift 2
            ;;
        -p|--path)
            PATH_ARG="$2"
            shift 2
            ;;
        -i|--include)
            INCLUDE_TAGS="$2"
            shift 2
            ;;
        -x|--exclude)
            EXCLUDE_TAGS="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            print_error "未知参数: $1"
            show_help
            exit 1
            ;;
    esac
done

# 验证环境参数
case $ENV in
    bitradex_test|prod|test)
        ;;
    *)
        print_error "无效的环境参数: $ENV"
        print_info "支持的环境: bitradex_test, prod, test"
        exit 1
        ;;
esac

# 创建报告目录
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORTS_DIR="reports/${ENV}_${TIMESTAMP}"
mkdir -p "$REPORTS_DIR"

# 环境名称映射
case $ENV in
    bitradex_test)
        ENV_DISPLAY="BitRadeX测试环境"
        ;;
    prod)
        ENV_DISPLAY="生产环境"
        ;;
    test)
        ENV_DISPLAY="通用测试环境"
        ;;
esac

# 构建Robot Framework命令（优先使用项目venv，确保可执行）
ROBOT_CMD="python3 -m robot"
if [ -x "./venv/bin/robot" ]; then
    ROBOT_SHEBANG=$(head -n 1 "./venv/bin/robot" | tr -d '\r')
    if [[ "$ROBOT_SHEBANG" == "#!"* ]]; then
        ROBOT_INTERPRETER=$(echo "$ROBOT_SHEBANG" | cut -c3- | awk '{print $1}')
        if [ -n "$ROBOT_INTERPRETER" ] && [ -x "$ROBOT_INTERPRETER" ]; then
            ROBOT_CMD="./venv/bin/robot"
        fi
    fi
fi

CMD="$ROBOT_CMD"
CMD="$CMD --outputdir $REPORTS_DIR"
CMD="$CMD --reporttitle 'BitRadeX API自动化测试报告 - $ENV_DISPLAY'"
CMD="$CMD --logtitle 'BitRadeX API自动化测试日志 - $ENV_DISPLAY'"
CMD="$CMD --name 'BitRadeX_API测试_$ENV'"
CMD="$CMD --variable TEST_ENV:$ENV"
CMD="$CMD --loglevel INFO"

# 添加标签过滤
if [ -n "$INCLUDE_TAGS" ]; then
    CMD="$CMD --include $INCLUDE_TAGS"
fi

if [ -n "$EXCLUDE_TAGS" ]; then
    CMD="$CMD --exclude $EXCLUDE_TAGS"
fi

# 添加测试路径
CMD="$CMD $PATH_ARG"

# 显示运行信息
echo ""
print_info "=== BitRadeX API自动化测试 ==="
print_info "环境: $ENV_DISPLAY ($ENV)"
print_info "测试路径: $PATH_ARG"
print_info "报告目录: $REPORTS_DIR"
if [ -n "$INCLUDE_TAGS" ]; then
    print_info "包含标签: $INCLUDE_TAGS"
fi
if [ -n "$EXCLUDE_TAGS" ]; then
    print_info "排除标签: $EXCLUDE_TAGS"
fi
echo ""
print_info "执行命令: $CMD"
echo ""

# 运行测试
print_info "开始执行测试..."
eval $CMD

# 检查运行结果
EXIT_CODE=$?
echo ""
if [ $EXIT_CODE -eq 0 ]; then
    print_success "测试执行完成!"
else
    print_warning "测试执行完成，但有失败的用例"
fi

# 生成中文简版报告（不影响原始Robot报告）
CN_REPORT_PATH="$REPORTS_DIR/chinese_report.html"
if [ -f "$REPORTS_DIR/output.xml" ]; then
    python3 scripts/generate_cn_report.py \
        --output-xml "$REPORTS_DIR/output.xml" \
        --output-html "$CN_REPORT_PATH" \
        --title "BitRadeX API 自动化测试中文报告 - $ENV_DISPLAY"
    if [ $? -eq 0 ]; then
        print_success "已生成中文报告: $(pwd)/$CN_REPORT_PATH"
    else
        print_warning "中文报告生成失败，不影响原始报告产出"
    fi
else
    print_warning "未找到 output.xml，跳过中文报告生成"
fi

# 显示报告路径
echo ""
print_info "=== 测试报告 ==="
print_info "报告目录: $(pwd)/$REPORTS_DIR"
print_info "HTML报告: $(pwd)/$REPORTS_DIR/report.html"
print_info "日志文件: $(pwd)/$REPORTS_DIR/log.html"
print_info "XML输出: $(pwd)/$REPORTS_DIR/output.xml"
print_info "中文报告: $(pwd)/$CN_REPORT_PATH"

# 如果在macOS上，提供打开报告的选项
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo ""
    print_info "在macOS上，您可以使用以下命令打开报告:"
    print_info "open $REPORTS_DIR/report.html"
fi

exit $EXIT_CODE
