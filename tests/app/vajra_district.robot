*** Settings ***
Documentation    Vajra District 接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取Vajra District列表
    [Documentation]    验证Vajra District列表接口功能
    [Tags]    app
    
    # 获取统一请求头
    &{headers}=    获取统一请求头
    
    # 设置查询参数
    &{params}=    Create Dictionary    version=new
    
    # 发送请求
    ${response}=    发送GET请求    /v1/app/public/vajra-district/list    params=&{params}    headers=&{headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 记录测试简报
    本次测试简报    获取Vajra District列表    /v1/app/public/vajra-district/list    ${response}