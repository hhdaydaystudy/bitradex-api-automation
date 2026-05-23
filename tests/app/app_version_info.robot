*** Settings ***
Documentation    应用版本信息接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取应用版本信息
    [Documentation]    验证应用版本信息接口功能
    [Tags]    app
    
    # 获取统一请求头
    &{headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/app/public/app-info/version?client=ios-test-flight&build=7034    headers=&{headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 记录测试简报
    本次测试简报    获取应用版本信息    /v1/app/public/app-info/version?client=ios-test-flight&build=7034    ${response}