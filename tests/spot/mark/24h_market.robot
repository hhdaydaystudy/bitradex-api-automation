*** Settings ***
Documentation    24小时行情
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取24小时行情数据
    [Documentation]    验证24小时行情接口基本功能获取24小时行情数据
    [Tags]    market
    # 获取统一请求头
    ${headers}=    获取统一请求头
    ${response}=    GET On Session    api_session    url=/v1/spot/market/public/ticker/24h    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
