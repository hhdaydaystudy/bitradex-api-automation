*** Settings ***
Documentation    应用分享信息接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取应用分享信息
    [Documentation]    验证应用分享信息接口功能
    [Tags]    app
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/app/public/app/share/info    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, dict)    响应数据应该是字典格式
    
    # 如果有数据，验证分享信息结构
    Run Keyword If    len($data) > 0    验证分享信息结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取应用分享信息    /v1/app/public/app/share/info    ${response}

*** Keywords ***
验证分享信息结构
    [Arguments]    ${data}
    [Documentation]    验证应用分享信息的数据结构
    
    # 验证data是字典类型
    Should Be True    isinstance($data, dict)    分享信息数据应该是字典格式
    
    # 记录数据结构
    Log    分享信息数据结构: ${data}
    
    # 获取字典的键值对数量
    ${keys}=    Get Dictionary Keys    ${data}
    ${count}=    Get Length    ${keys}
    Log    分享信息数据包含 ${count} 个字段
    
    # 如果包含常见字段，进行验证
    ${has_title}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${data}    title
    Run Keyword If    ${has_title}    Log    包含标题字段: ${data['title']}
    
    ${has_content}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${data}    content
    Run Keyword If    ${has_content}    Log    包含内容字段: ${data['content']}
    
    ${has_url}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${data}    url
    Run Keyword If    ${has_url}    Log    包含链接字段: ${data['url']}