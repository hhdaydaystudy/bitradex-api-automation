*** Settings ***
Documentation    开屏广告语言列表接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取开屏广告语言列表
    [Documentation]    验证开屏广告语言列表接口功能
    [Tags]    app
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/app/public/open-screen/list/lang    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证语言列表结构
    Run Keyword If    isinstance($data, list)    验证语言列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证语言字典结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取开屏广告语言列表    /v1/app/public/open-screen/list/lang    ${response}

*** Keywords ***
验证语言列表结构
    [Arguments]    ${lang_list}
    [Documentation]    验证语言列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($lang_list, list)    语言数据应该是列表格式
    
    # 记录列表长度
    ${length}=    Get Length    ${lang_list}
    Log    语言列表包含 ${length} 个语言项
    
    # 如果列表不为空，验证第一个语言项的结构
    Run Keyword If    ${length} > 0    验证语言项结构    ${lang_list[0]}

验证语言字典结构
    [Arguments]    ${lang_dict}
    [Documentation]    验证语言字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($lang_dict, dict)    语言数据应该是字典格式
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${lang_dict}
    ${count}=    Get Length    ${keys}
    Log    语言字典包含 ${count} 个字段
    
    # 记录字典内容
    Log    语言字典内容: ${lang_dict}

验证语言项结构
    [Arguments]    ${lang_item}
    [Documentation]    验证单个语言项的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($lang_item, dict)    语言项应该是字典格式
    
    # 记录语言项内容
    Log    语言项内容: ${lang_item}
    
    # 检查常见字段
    ${has_code}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${lang_item}    code
    Run Keyword If    ${has_code}    Log    语言代码: ${lang_item['code']}
    
    ${has_name}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${lang_item}    name
    Run Keyword If    ${has_name}    Log    语言名称: ${lang_item['name']}
    
    ${has_lang}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${lang_item}    lang
    Run Keyword If    ${has_lang}    Log    语言标识: ${lang_item['lang']}