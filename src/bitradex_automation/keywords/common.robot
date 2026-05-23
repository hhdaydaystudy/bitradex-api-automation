*** Settings ***
Documentation    通用关键字库
Library          RequestsLibrary
Library          JSONLibrary
Library          Collections
Library          String
Library          DateTime
Library          OperatingSystem

*** Variables ***
${DEFAULT_TIMEOUT}    30s
${RETRY_TIMES}        3

*** Keywords ***
设置测试环境
    [Documentation]    设置测试环境，支持多环境配置
    [Arguments]    ${env}=bitradex_test
    
    Log    设置环境: ${env}
    
    # 根据环境设置相应的配置
    IF    '${env}' == 'test'
        Set Global Variable    ${BASE_URL}    https://api.example.com
        Set Global Variable    ${ENV_NAME}    测试环境
        Set Global Variable    ${TIMEOUT}    30
        Set Global Variable    ${HOST_NAME}    api.example.com
        Set Global Variable    ${APP_PREFIX}    Test
    ELSE IF    '${env}' == 'prod'
        Set Global Variable    ${BASE_URL}    https://app.bitradex.mobi
        Set Global Variable    ${ENV_NAME}    生产环境
        Set Global Variable    ${TIMEOUT}    30
        Set Global Variable    ${HOST_NAME}    app.bitradex.mobi
        Set Global Variable    ${APP_PREFIX}    Prod
        Set Global Variable    ${CLIENT_CODE}    9F387CCE-760C-4AED-80BB-787B82D2C94D
        Set Global Variable    ${DEFAULT_APP_VERSION}    1.1.9
        Set Global Variable    ${DEFAULT_BUILD_CODE}     7032
        Set Global Variable    ${DEFAULT_APP_CHANNEL}    ios-prod
    ELSE
        # 默认为bitradex_test环境
        Set Global Variable    ${BASE_URL}    https://app.bitradex-test.com
        Set Global Variable    ${ENV_NAME}    BitRadeX测试环境
        Set Global Variable    ${TIMEOUT}    30
        Set Global Variable    ${HOST_NAME}    app.bitradex-test.com
        Set Global Variable    ${APP_PREFIX}    Test
        Set Global Variable    ${CLIENT_CODE}    9F387CCE-760C-4AED-80BB-787B82D2C94D
        Set Global Variable    ${DEFAULT_APP_VERSION}    1.2.0
        Set Global Variable    ${DEFAULT_BUILD_CODE}     7034
        Set Global Variable    ${DEFAULT_APP_CHANNEL}    ios-test-flight
    END
    
    Log    已设置测试环境: ${ENV_NAME} (${BASE_URL})
    
    # 创建会话
    Create Session    api_session    ${BASE_URL}    timeout=${TIMEOUT}    debug=1

测试环境初始化
    [Documentation]    初始化测试环境，设置默认配置
    [Arguments]    ${env}=bitradex_test
    ${cli_env}=    Get Variable Value    \${TEST_ENV}    ${env}
    IF    '${cli_env}' == '${env}'
        Log    未检测到命令行TEST_ENV变量，使用默认值: ${env}
    ELSE
        Log    检测到命令行TEST_ENV变量: ${cli_env}
    END
    设置测试环境    ${cli_env}
    Log    测试环境初始化完成

验证接口响应成功
    [Documentation]    验证接口响应状态码为200
    [Arguments]    ${response}
    Should Be Equal As Integers    ${response.status_code}    200
    ${status_code}=    Set Variable    ${response.status_code}
    Log    接口响应成功，状态码: ${status_code}

验证接口响应状态码
    [Documentation]    验证接口响应状态码
    [Arguments]    ${response}    ${expected_status}
    Should Be Equal As Integers    ${response.status_code}    ${expected_status}
    ${status_code}=    Set Variable    ${response.status_code}
    Log    状态码验证通过: ${status_code}

验证响应包含字段
    [Documentation]    验证响应JSON包含指定字段
    [Arguments]    ${response}    ${field_name}
    ${json_data}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_data}    ${field_name}
    Log    响应包含字段: ${field_name}

验证响应字段值
    [Documentation]    验证响应JSON字段的值
    [Arguments]    ${response}    ${field_path}    ${expected_value}
    验证响应JSON字段    ${response}    ${field_path}    ${expected_value}

获取响应字段值
    [Documentation]    获取响应JSON中指定字段的值
    [Arguments]    ${response}    ${field_path}
    ${value}=    获取响应JSON字段值    ${response}    ${field_path}
    RETURN    ${value}

等待并重试
    [Documentation]    等待指定时间后重试操作
    [Arguments]    ${keyword}    ${retry_times}=${RETRY_TIMES}    ${wait_time}=2s    @{args}
    FOR    ${i}    IN RANGE    ${retry_times}
        ${status}    ${result}=    Run Keyword And Ignore Error    ${keyword}    @{args}
        Exit For Loop If    '${status}' == 'PASS'
        Run Keyword If    ${i} < ${retry_times - 1}    Sleep    ${wait_time}
    END
    Run Keyword If    '${status}' == 'FAIL'    Fail    重试${retry_times}次后仍然失败: ${result}
    RETURN    ${result}

生成随机字符串
    [Documentation]    生成指定长度的随机字符串
    [Arguments]    ${length}=8
    ${random_string}=    Generate Random String    ${length}
    RETURN    ${random_string}

生成随机邮箱
    [Documentation]    生成随机邮箱地址
    ${random_part}=    生成随机字符串    8
    ${email}=    Set Variable    test_${random_part}@example.com
    RETURN    ${email}

生成随机手机号
    [Documentation]    生成随机手机号
    ${random_part}=    Generate Random String    8    [NUMBERS]
    ${phone}=    Set Variable    138${random_part}
    RETURN    ${phone}

创建测试数据
    [Documentation]    创建通用测试数据
    ${random_name}=    生成随机字符串
    ${email}=    生成随机邮箱
    ${phone}=    生成随机手机号
    ${timestamp}=    Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    &{test_data}=    Create Dictionary
    ...    name=测试用户_${random_name}
    ...    email=${email}
    ...    phone=${phone}
    ...    timestamp=${timestamp}
    RETURN    &{test_data}

记录接口调用信息
    [Documentation]    记录接口调用的详细信息
    [Arguments]    ${method}    ${endpoint}    ${response}
    Log    ========== 接口调用信息 ==========
    Log    请求方法: ${method}
    Log    请求地址: ${endpoint}
    ${status_code}=    Set Variable    ${response.status_code}
    ${response_time}=    Set Variable    ${response.elapsed.total_seconds()}
    Log    响应状态码: ${status_code}
    Log    响应时间: ${response_time}秒
    打印响应内容    ${response}
    Log    ================================

验证响应时间
    [Documentation]    验证接口响应时间是否在预期范围内
    [Arguments]    ${response}    ${max_time}=5.0
    ${response_time}=    Set Variable    ${response.elapsed.total_seconds()}
    Should Be True    ${response_time} <= ${max_time}
    Log    响应时间验证通过: ${response_time}秒 <= ${max_time}秒

发送GET请求
    [Documentation]    发送GET请求
    [Arguments]    ${endpoint}    ${params}=${EMPTY}    ${headers}=${EMPTY}
    ${response}=    GET On Session    api_session    ${endpoint}    params=${params}    headers=${headers}
    RETURN    ${response}

发送POST请求
    [Documentation]    发送POST请求
    [Arguments]    ${endpoint}    ${data}=${EMPTY}    ${json_data}=${EMPTY}    ${headers}=${EMPTY}
    ${response}=    POST On Session    api_session    ${endpoint}    data=${data}    json=${json_data}    headers=${headers}
    RETURN    ${response}

获取响应JSON字段值
    [Documentation]    获取响应JSON中指定字段的值
    [Arguments]    ${response}    ${field_path}
    ${json_data}=    Set Variable    ${response.json()}
    ${value}=    Get From Dictionary    ${json_data}    ${field_path}
    RETURN    ${value}

验证响应JSON字段
    [Documentation]    验证响应JSON字段的值
    [Arguments]    ${response}    ${field_path}    ${expected_value}
    ${json_data}=    Set Variable    ${response.json()}
    ${actual_value}=    Get From Dictionary    ${json_data}    ${field_path}
    Should Be Equal    ${actual_value}    ${expected_value}

打印响应内容
    [Documentation]    打印响应内容用于调试
    [Arguments]    ${response}
    ${status_code}=    Set Variable    ${response.status_code}
    ${headers}=    Set Variable    ${response.headers}
    ${text}=    Set Variable    ${response.text}
    Log    响应状态码: ${status_code}
    Log    响应头: ${headers}
    Log    响应体: ${text}

完整输出JSON响应
    [Documentation]    输出纯净JSON数据
    [Arguments]    ${response}
    
    ${json_data}=    Set Variable    ${response.json()}
    ${json_str}=    Evaluate    json.dumps($json_data, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes



清理测试数据
    [Documentation]    清理测试过程中创建的数据
    Log    开始清理测试数据
    # 这里可以添加具体的清理逻辑
    Log    测试数据清理完成

本次测试简报
    [Documentation]    根据测试执行情况自动生成详细的测试过程总结
    [Arguments]    ${test_name}    ${api_path}    ${response}
    
    # 获取响应状态码
    ${status_code}=    Set Variable    ${response.status_code}
    
    # 检查是否有JSON数据
    ${has_data}=    Run Keyword And Return Status    Should Contain    ${response.text}    "data"
    ${data_status}=    Set Variable If    ${has_data}    通过    无数据字段
    
    # 判断测试结果和失败原因
    ${test_result}=    Set Variable If    ${status_code} == 200 and ${has_data}    PASS    FAIL
    ${failure_reason}=    Set Variable If    ${status_code} != 200    状态码异常(期望:200,实际:${status_code})    数据验证失败
    
    # 构建完整的测试简报内容
    ${summary_content}=    Set Variable    🧪 测试过程: ${test_name} | 📡 请求接口: ${api_path} | 📊 响应状态: ${status_code} | ✅ 数据验证: ${data_status} | 🎯 测试结果: ${test_result}
    ${final_summary}=    Set Variable If    '${test_result}' == 'FAIL'    ${summary_content} | ❌ 失败原因: ${failure_reason}    ${summary_content}
    
    # 在同一层级下输出完整的测试简报
    Log    ${final_summary}

获取统一请求头
    [Documentation]    获取统一的应用请求头配置
    [Arguments]    ${app_channel}=${DEFAULT_APP_CHANNEL}    ${app_version}=${DEFAULT_APP_VERSION}    ${build_code}=${DEFAULT_BUILD_CODE}    ${token}=${EMPTY}
    
    &{headers}=    Create Dictionary
    ...    user-agent=BitradeX-${APP_PREFIX} ${app_version}(${build_code});iPhone
    ...    app-version-name=${app_version}
    ...    client-lang=cn
    ...    check_agent=app_traffic
    ...    api-version=1
    ...    content-type=application/json
    ...    app-version-code=${build_code}
    ...    app-channel=${app_channel}
    ...    app-os=ios
    ...    platform=USER
    ...    client-code=${CLIENT_CODE}
    ...    client-device-name=iPhone
    ...    accept=application/json, text/plain, */*
    ...    lang=cn
    ...    accept-language=zh_CN
    ...    platform-account-id=9
    ...    tenant-id=1
    ...    device=app
    ...    host=${HOST_NAME}
    
    # 如果提供了token，则添加到header中
    IF    '${token}' != '${EMPTY}'
        Set To Dictionary    ${headers}    authorization=Bearer ${token}    token=${token}
    END
    
    RETURN    &{headers}

刷新Token并重试
    [Documentation]    当Token过期时，自动使用refreshToken刷新并重试请求
    [Arguments]    ${endpoint}    ${refresh_token}    ${params}=${EMPTY}    ${method}=GET
    
    Log    Token已过期，尝试使用refreshToken刷新...
    
    # 获取刷新接口的Header
    ${headers}=    获取统一请求头    app_version=1.2.7    build_code=7050
    
    # 发送刷新请求
    ${resp}=    POST On Session    api_session    url=/v1/uaa/authorize/token/refresh?refreshToken=${refresh_token}    headers=${headers}    json={}
    
    IF    ${resp.status_code} == 200 and ${resp.json()['code']} == 0
        ${new_access_token}=    Set Variable    ${resp.json()['data']['accessToken']}
        ${new_refresh_token}=    Set Variable    ${resp.json()['data']['refreshToken']}
        Log    Token刷新成功！
        
        # 更新全局变量以便后续使用
        Set Global Variable    ${ACCESS_TOKEN}    ${new_access_token}
        Set Global Variable    ${REFRESH_TOKEN}    ${new_refresh_token}
        
        # 使用新Token重新构造Header并重试原请求
        ${new_headers}=    获取统一请求头    token=${new_access_token}
        ${has_user_id}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${params}    user-id
        IF    ${has_user_id}
            Set To Dictionary    ${new_headers}    uid=${params['user-id']}
        END
        
        IF    '${method}' == 'GET'
            ${final_resp}=    GET On Session    api_session    ${endpoint}    params=${params}    headers=${new_headers}
        ELSE
            ${final_resp}=    POST On Session    api_session    ${endpoint}    json=${params}    headers=${new_headers}
        END
        
        RETURN    ${final_resp}
    ELSE
        Fail    Token刷新失败: ${resp.text}
    END
