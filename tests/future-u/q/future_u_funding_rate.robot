*** Settings ***
Documentation    期货U本位资金费率接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位资金费率_BTC
    [Documentation]    验证期货U本位资金费率接口功能（BTC/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/funding-rate    headers=${headers}    params=symbol=btc_usdt
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    Should Contain    ${data}    symbol
    Should Contain    ${data}    fundingRate
    Should Contain    ${data}    nextCollectionTime
    Should Contain    ${data}    collectionInternal
    Should Be Equal As Strings    ${data['symbol']}    btc_usdt

获取期货U本位资金费率_ETH
    [Documentation]    验证期货U本位资金费率接口功能（ETH/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/funding-rate    headers=${headers}    params=symbol=eth_usdt
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    Should Contain    ${data}    symbol
    Should Contain    ${data}    fundingRate
    Should Contain    ${data}    nextCollectionTime
    Should Contain    ${data}    collectionInternal
    Should Be Equal As Strings    ${data['symbol']}    eth_usdt

获取期货U本位资金费率_SOL
    [Documentation]    验证期货U本位资金费率接口功能（SOL/USDT）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/funding-rate    headers=${headers}    params=symbol=sol_usdt
    验证接口响应成功    ${response}
    Should Not Be Empty    ${response.json()['data']}
    ${data}=    Set Variable    ${response.json()['data']}
    Should Contain    ${data}    symbol
    Should Contain    ${data}    fundingRate
    Should Contain    ${data}    nextCollectionTime
    Should Contain    ${data}    collectionInternal
    Should Be Equal As Strings    ${data['symbol']}    sol_usdt

获取期货U本位资金费率_无效交易对
    [Documentation]    验证期货U本位资金费率接口错误处理（无效交易对）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/funding-rate    headers=${headers}    params=symbol=invalid_symbol
    Should Be True    ${response.status_code} >= 400 or ${response.json()['code']} != 0

获取期货U本位资金费率_缺少参数
    [Documentation]    验证期货U本位资金费率接口参数验证（缺少symbol参数）
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/funding-rate    headers=${headers}
    Should Be True    ${response.status_code} >= 400 or ${response.json()['code']} != 0