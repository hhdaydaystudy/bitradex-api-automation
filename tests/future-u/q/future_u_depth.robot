*** Settings ***
Documentation    期货U本位深度数据接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位深度数据_BTC
    [Documentation]    验证期货U本位深度数据接口功能（BTC/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=symbol=btc_usdt&level=100
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    # 验证数据结构
    Should Contain    ${data}    t
    Should Contain    ${data}    s
    Should Contain    ${data}    u
    Should Contain    ${data}    b
    Should Contain    ${data}    a
    # 验证交易对符号
    Should Be Equal As Strings    ${data['s']}    btc_usdt
    # 验证时间戳
    Should Be True    isinstance(${data['t']}, int)
    Should Be True    ${data['t']} > 0

获取期货U本位深度数据_ETH
    [Documentation]    验证期货U本位深度数据接口功能（ETH/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=symbol=eth_usdt&level=100
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    # 验证数据结构
    Should Contain    ${data}    t
    Should Contain    ${data}    s
    Should Contain    ${data}    u
    Should Contain    ${data}    b
    Should Contain    ${data}    a
    # 验证交易对符号
    Should Be Equal As Strings    ${data['s']}    eth_usdt
    # 验证时间戳
    Should Be True    isinstance(${data['t']}, int)
    Should Be True    ${data['t']} > 0

获取期货U本位深度数据_SOL
    [Documentation]    验证期货U本位深度数据接口功能（SOL/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=symbol=sol_usdt&level=100
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    # 验证数据结构
    Should Contain    ${data}    t
    Should Contain    ${data}    s
    Should Contain    ${data}    u
    Should Contain    ${data}    b
    Should Contain    ${data}    a
    # 验证交易对符号
    Should Be Equal As Strings    ${data['s']}    sol_usdt
    # 验证时间戳
    Should Be True    isinstance(${data['t']}, int)
    Should Be True    ${data['t']} > 0

获取期货U本位深度数据_不同深度级别
    [Documentation]    验证期货U本位深度数据接口不同深度级别功能
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=symbol=btc_usdt&level=1000
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    # 验证数据结构
    Should Contain    ${data}    t
    Should Contain    ${data}    s
    Should Contain    ${data}    u
    Should Contain    ${data}    b
    Should Contain    ${data}    a
    # 验证交易对符号
    Should Be Equal As Strings    ${data['s']}    btc_usdt

获取期货U本位深度数据_无效交易对
    [Documentation]    验证期货U本位深度数据接口错误处理（无效交易对）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=symbol=invalid_pair&level=100
    # 验证错误响应
    Should Be True    ${response.status_code} >= 400 or ${response.json()['code']} != 0

获取期货U本位深度数据_缺少参数
    [Documentation]    验证期货U本位深度数据接口参数验证（缺少symbol参数）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/depth    headers=${headers}    params=level=100
    # 验证错误响应
    Should Be True    ${response.status_code} >= 400 or ${response.json()['code']} != 0