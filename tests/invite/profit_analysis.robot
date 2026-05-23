*** Settings ***
Documentation    用户及团队收益分析-获取用户收益信息
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Variables ***
${USER_ID}       ${EMPTY}
${TOKEN_FILE}    ${EXECDIR}/.bitradex_tokens.json
${ACCESS_TOKEN}  ${EMPTY}
${REFRESH_TOKEN}  ${EMPTY}

*** Test Cases ***
获取用户收益信息
    [Documentation]    验证获取用户收益信息接口功能
    [Tags]    invite    profit
    
    Set Log Level    INFO
    
    ${access_token}=    Get Variable Value    \${ACCESS_TOKEN}    ${EMPTY}
    ${refresh_token}=    Get Variable Value    \${REFRESH_TOKEN}    ${EMPTY}
    IF    '${access_token}' == '${EMPTY}' or '${refresh_token}' == '${EMPTY}'
        ${env}=    Get Variable Value    \${TEST_ENV}    bitradex_test
        ${token_file}=    Set Variable    ${EXECDIR}/.bitradex_tokens_${env}.json
        ${token_file_exists}=    Run Keyword And Return Status    File Should Exist    ${token_file}
        IF    not ${token_file_exists}
            ${token_file}=    Set Variable    ${TOKEN_FILE}
            ${token_file_exists}=    Run Keyword And Return Status    File Should Exist    ${token_file}
        END
        IF    not ${token_file_exists}
            ${token_file}=    Set Variable    %{HOME}/.bitradex_tokens.json
            File Should Exist    ${token_file}
        END
        ${token_text}=    Get File    ${token_file}
        ${token_json}=    Evaluate    json.loads($token_text)    json
        IF    '${access_token}' == '${EMPTY}'
            ${access_token}=    Get From Dictionary    ${token_json}    accessToken
        END
        IF    '${refresh_token}' == '${EMPTY}'
            ${refresh_token}=    Get From Dictionary    ${token_json}    refreshToken
        END
    END
    Should Not Be Empty    ${access_token}
    Should Not Be Empty    ${refresh_token}
    Run Keyword If    '${access_token}' == 'REPLACE_ME'    Fail    accessToken 未配置，请修改 ${TOKEN_FILE} 中的 accessToken
    Run Keyword If    '${refresh_token}' == 'REPLACE_ME'    Fail    refreshToken 未配置，请修改 ${TOKEN_FILE} 中的 refreshToken
    
    ${user_id}=    Set Variable    ${USER_ID}
    IF    '${user_id}' == '${EMPTY}'
        ${parts}=    Split String    ${access_token}    .
        ${payload_b64}=    Set Variable    ${parts[1]}
        ${payload}=    Evaluate    __import__('json').loads(__import__('base64').urlsafe_b64decode(($payload_b64 + '=' * (-len($payload_b64) % 4)).encode('utf-8')).decode('utf-8'))
        ${has_user_id}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${payload}    userId
        IF    ${has_user_id}
            ${user_id}=    Set Variable    ${payload['userId']}
        ELSE
            ${user_id}=    Set Variable    ${payload['accountId']}
        END
    END
    ${user_id}=    Convert To String    ${user_id}
    
    # 设置查询参数
    &{params}=    Create Dictionary    user-id=${user_id}
    
    # 获取统一请求头
    ${headers}=    获取统一请求头    app_version=1.2.7    build_code=7051    token=${access_token}
    Set To Dictionary    ${headers}    uid=${user_id}
    
    # 发送请求
    ${response}=    GET On Session    api_session    /v1/invite/public/user-team/profit/user    params=&{params}    headers=${headers}    expected_status=any
    
    # 如果Token过期（HTTP 401 或业务code=401），则自动刷新并重试
    ${has_code}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${response.json()}    code
    ${biz_code}=    Set Variable    ${EMPTY}
    IF    ${has_code}
        ${biz_code}=    Set Variable    ${response.json()['code']}
    END
    IF    ${response.status_code} == 401 or '${biz_code}' == '401'
        ${refresh_status}    ${refresh_result}=    Run Keyword And Ignore Error    刷新Token并重试    /v1/invite/public/user-team/profit/user    ${refresh_token}    params=${params}
        IF    '${refresh_status}' == 'PASS'
            ${response}=    Set Variable    ${refresh_result}
        ELSE
            Skip    Token已失效且refreshToken不可用: ${refresh_result}
        END
    END
    
    # 验证响应
    验证接口响应成功    ${response}
    ${env}=    Get Variable Value    \${TEST_ENV}    bitradex_test
    ${resp_json}=    Set Variable    ${response.json()}
    ${resp_code}=    Get From Dictionary    ${resp_json}    code
    IF    '${env}' == 'bitradex_test' and ${resp_code} == 401
        Skip    测试环境该账号暂无权限/登录态不支持该接口，返回 code=401
    END
    验证响应字段值    ${response}    code    ${0}
    验证响应包含字段    ${response}    data
    
    # 验证具体业务数据
    ${data}=    Get From Dictionary    ${response.json()}    data
    Dictionary Should Contain Key    ${data}    uid
    Dictionary Should Contain Key    ${data}    level
    Dictionary Should Contain Key    ${data}    totalEarnings
    
    Log    用户 ${user_id} 的总收益为: ${data['totalEarnings']}
    完整输出JSON响应    ${response}
    
    # 记录测试简报
    本次测试简报    获取用户收益信息    /v1/invite/public/user-team/profit/user    ${response}
