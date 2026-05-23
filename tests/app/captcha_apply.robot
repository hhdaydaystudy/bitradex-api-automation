*** Settings ***
Documentation    验证码申请接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
申请验证码
    [Documentation]    验证验证码请求接口功能
    [Tags]    app
    
    # 设置查询参数
    &{params}=    Create Dictionary    type=2
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/app/public/captcha/apply    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 记录测试简报
    本次测试简报    请求验证码    /v1/app/public/captcha/apply    ${response}