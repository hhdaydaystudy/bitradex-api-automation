*** Settings ***
Documentation    热门市场排行榜接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取热门市场排行榜
    [Documentation]    验证热门市场排行榜接口功能
    [Tags]    market
    # 设置查询参数
    &{params}=    Create Dictionary    marketTopType=HOT
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/spot/market/public/top/market-top-symbol    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}