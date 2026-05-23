pipeline {
    agent any
    
    parameters {
        choice(
            name: 'TEST_ENV',
            choices: ['bitradex_test', 'prod', 'test'],
            description: '选择测试环境'
        )
        string(
            name: 'TEST_PATH',
            defaultValue: 'tests',
            description: '测试用例路径 (例如: tests/future-u, tests/spot)'
        )
        string(
            name: 'INCLUDE_TAGS',
            defaultValue: '',
            description: '包含的标签 (例如: smoke, regression)'
        )
        string(
            name: 'EXCLUDE_TAGS',
            defaultValue: '',
            description: '排除的标签 (例如: slow, manual)'
        )
        booleanParam(
            name: 'SEND_NOTIFICATION',
            defaultValue: true,
            description: '是否发送测试结果通知'
        )
        string(
            name: 'TOKEN_FILE_CREDENTIALS_ID',
            defaultValue: '',
            description: 'Jenkins凭据ID(Secret file)，内容为 {"accessToken":"...","refreshToken":"..."}'
        )
    }
    
    environment {
        // Python虚拟环境路径
        VENV_PATH = "${WORKSPACE}/venv"
        // 测试报告路径
        REPORTS_PATH = "${WORKSPACE}/reports"
        // 时间戳用于报告目录
        BUILD_TIMESTAMP = sh(script: "date '+%Y%m%d_%H%M%S'", returnStdout: true).trim()
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo '检出代码...'
                checkout scm
                
                // 显示构建信息
                script {
                    echo "构建参数:"
                    echo "- 测试环境: ${params.TEST_ENV}"
                    echo "- 测试路径: ${params.TEST_PATH}"
                    echo "- 包含标签: ${params.INCLUDE_TAGS}"
                    echo "- 排除标签: ${params.EXCLUDE_TAGS}"
                    echo "- 构建时间戳: ${BUILD_TIMESTAMP}"
                }
            }
        }
        
        stage('Setup Environment') {
            steps {
                echo '设置Python环境...'
                sh '''
                    # 创建Python虚拟环境
                    python3 -m venv ${VENV_PATH}
                    
                    # 激活虚拟环境并安装依赖
                    . ${VENV_PATH}/bin/activate
                    pip install --upgrade pip
                    pip install -r requirements.txt
                    
                    # 验证安装
                    robot --version
                '''
                script {
                    if (params.TOKEN_FILE_CREDENTIALS_ID && params.TOKEN_FILE_CREDENTIALS_ID.trim() != '') {
                        withCredentials([file(credentialsId: params.TOKEN_FILE_CREDENTIALS_ID, variable: 'TOKENS_FILE')]) {
                            sh """
                                cp "\$TOKENS_FILE" "${WORKSPACE}/.bitradex_tokens.json"
                            """
                        }
                    }
                }
            }
        }
        
        stage('Validate Test Files') {
            steps {
                echo '验证测试文件语法...'
                sh '''
                    . ${VENV_PATH}/bin/activate
                    robot --dryrun ${TEST_PATH}
                '''
            }
        }
        
        stage('Run Tests') {
            steps {
                echo '运行API自动化测试...'
                script {
                    // 构建测试命令
                    def testCommand = ". ${VENV_PATH}/bin/activate && ./scripts/run_test_with_reports.sh"
                    testCommand += " -e ${params.TEST_ENV}"
                    testCommand += " -p ${params.TEST_PATH}"
                    
                    if (params.INCLUDE_TAGS) {
                        testCommand += " -i ${params.INCLUDE_TAGS}"
                    }
                    
                    if (params.EXCLUDE_TAGS) {
                        testCommand += " -x ${params.EXCLUDE_TAGS}"
                    }
                    
                    echo "执行测试命令: ${testCommand}"
                    
                    // 执行测试，即使失败也继续后续步骤
                    sh script: testCommand, returnStatus: true
                }
            }
        }
        
        stage('Archive Results') {
            steps {
                echo '归档测试结果...'
                script {
                    // 查找最新的测试报告目录
                    def latestReport = sh(
                        script: "ls -t ${REPORTS_PATH} | head -1",
                        returnStdout: true
                    ).trim()
                    
                    if (latestReport) {
                        echo "最新测试报告目录: ${latestReport}"
                        
                        // 归档测试报告
                        archiveArtifacts artifacts: "reports/${latestReport}/**/*", 
                                       allowEmptyArchive: true,
                                       fingerprint: true
                        
                        // 发布Robot Framework测试结果
                        publishHTML([
                            allowMissing: false,
                            alwaysLinkToLastBuild: true,
                            keepAll: true,
                            reportDir: "reports/${latestReport}",
                            reportFiles: 'report.html',
                            reportName: 'Robot Framework Test Report',
                            reportTitles: 'API自动化测试报告'
                        ])
                        
                        // 发布详细日志
                        publishHTML([
                            allowMissing: false,
                            alwaysLinkToLastBuild: false,
                            keepAll: true,
                            reportDir: "reports/${latestReport}",
                            reportFiles: 'log.html',
                            reportName: 'Robot Framework Test Log',
                            reportTitles: 'API自动化测试日志'
                        ])
                        
                        // 解析测试结果
                        def outputXml = "reports/${latestReport}/output.xml"
                        if (fileExists(outputXml)) {
                            // 使用Robot Framework插件解析结果
                            step([
                                $class: 'RobotPublisher',
                                outputPath: "reports/${latestReport}",
                                outputFileName: 'output.xml',
                                reportFileName: 'report.html',
                                logFileName: 'log.html',
                                disableArchiveOutput: false,
                                passThreshold: 100,
                                unstableThreshold: 90,
                                onlyCritical: true,
                                otherFiles: ''
                            ])
                        }
                    } else {
                        error "未找到测试报告目录"
                    }
                }
            }
        }
    }
    
    post {
        always {
            echo '清理工作空间...'
            // 保留报告，清理其他临时文件
            sh '''
                # 清理Python缓存
                find . -type d -name "__pycache__" -exec rm -rf {} + || true
                find . -type f -name "*.pyc" -delete || true
                rm -f .bitradex_tokens.json || true
                
                # 清理虚拟环境（可选）
                # rm -rf ${VENV_PATH} || true
            '''
        }
        
        success {
            echo '测试执行成功！'
            script {
                if (params.SEND_NOTIFICATION) {
                    // 发送成功通知（需要配置邮件或其他通知插件）
                    emailext (
                        subject: "✅ API自动化测试成功 - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                        body: """
                        <h3>API自动化测试执行成功</h3>
                        <p><strong>项目:</strong> ${env.JOB_NAME}</p>
                        <p><strong>构建号:</strong> ${env.BUILD_NUMBER}</p>
                        <p><strong>测试环境:</strong> ${params.TEST_ENV}</p>
                        <p><strong>测试路径:</strong> ${params.TEST_PATH}</p>
                        <p><strong>构建时间:</strong> ${BUILD_TIMESTAMP}</p>
                        <p><strong>查看报告:</strong> <a href="${env.BUILD_URL}Robot_Framework_Test_Report/">测试报告</a></p>
                        """,
                        to: "${env.CHANGE_AUTHOR_EMAIL}",
                        mimeType: 'text/html'
                    )
                }
            }
        }
        
        failure {
            echo '测试执行失败！'
            script {
                if (params.SEND_NOTIFICATION) {
                    // 发送失败通知
                    emailext (
                        subject: "❌ API自动化测试失败 - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                        body: """
                        <h3>API自动化测试执行失败</h3>
                        <p><strong>项目:</strong> ${env.JOB_NAME}</p>
                        <p><strong>构建号:</strong> ${env.BUILD_NUMBER}</p>
                        <p><strong>测试环境:</strong> ${params.TEST_ENV}</p>
                        <p><strong>测试路径:</strong> ${params.TEST_PATH}</p>
                        <p><strong>构建时间:</strong> ${BUILD_TIMESTAMP}</p>
                        <p><strong>查看日志:</strong> <a href="${env.BUILD_URL}console">构建日志</a></p>
                        <p><strong>查看报告:</strong> <a href="${env.BUILD_URL}Robot_Framework_Test_Report/">测试报告</a></p>
                        """,
                        to: "${env.CHANGE_AUTHOR_EMAIL}",
                        mimeType: 'text/html'
                    )
                }
            }
        }
        
        unstable {
            echo '测试部分失败！'
            script {
                if (params.SEND_NOTIFICATION) {
                    // 发送不稳定通知
                    emailext (
                        subject: "⚠️ API自动化测试部分失败 - ${env.JOB_NAME} #${env.BUILD_NUMBER}",
                        body: """
                        <h3>API自动化测试部分失败</h3>
                        <p><strong>项目:</strong> ${env.JOB_NAME}</p>
                        <p><strong>构建号:</strong> ${env.BUILD_NUMBER}</p>
                        <p><strong>测试环境:</strong> ${params.TEST_ENV}</p>
                        <p><strong>测试路径:</strong> ${params.TEST_PATH}</p>
                        <p><strong>构建时间:</strong> ${BUILD_TIMESTAMP}</p>
                        <p><strong>查看报告:</strong> <a href="${env.BUILD_URL}Robot_Framework_Test_Report/">测试报告</a></p>
                        """,
                        to: "${env.CHANGE_AUTHOR_EMAIL}",
                        mimeType: 'text/html'
                    )
                }
            }
        }
    }
}
