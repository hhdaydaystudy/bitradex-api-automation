*** Settings ***
Documentation    Banner列表接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取Banner列表
    [Documentation]    验证Banner列表接口功能
    [Tags]    app
    
    # 设置查询参数
    &{params}=    Create Dictionary    type=2
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/app/public/banner/listByApp    params=&{params}    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证Banner项结构
    Run Keyword If    isinstance($data, list)    验证Banner列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证Banner字典结构    ${data}
    
    # 记录测试简报
    Log    获取Banner列表 /v1/app/public/banner/listByApp status=${response.status_code}

*** Keywords ***
验证Banner列表结构
    [Arguments]    ${banner_list}
    [Documentation]    验证Banner列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($banner_list, list)    Banner数据应该是列表格式
    
    # 记录列表长度
    ${length}=    Get Length    ${banner_list}
    Log    Banner列表包含 ${length} 个Banner项
    
    # 如果列表不为空，验证第一个Banner项的结构
    Run Keyword If    ${length} > 0    验证Banner项结构    ${banner_list[0]}

验证Banner字典结构
    [Arguments]    ${banner_dict}
    [Documentation]    验证Banner字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($banner_dict, dict)    Banner数据应该是字典格式
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${banner_dict}
    ${count}=    Get Length    ${keys}
    Log    Banner字典包含 ${count} 个字段
    
    # 记录所有键
    Log    Banner字典包含的字段: ${keys}

验证Banner项结构
    [Arguments]    ${banner_item}
    [Documentation]    验证单个Banner项的数据结构
    
    # 验证Banner项是字典类型
    Should Be True    isinstance($banner_item, dict)    Banner项应该是字典格式
    
    # 记录Banner项结构
    Log    Banner项数据结构: ${banner_item}
    
    # 获取Banner项的字段
    ${keys}=    Get Dictionary Keys    ${banner_item}
    ${count}=    Get Length    ${keys}
    Log    Banner项包含 ${count} 个字段: ${keys}
    
    # 验证常见字段（如果存在）
    ${has_id}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    id
    Run Keyword If    ${has_id}    Log    Banner ID: ${banner_item['id']}
    
    ${has_title}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    title
    Run Keyword If    ${has_title}    Log    Banner标题: ${banner_item['title']}
    
    ${has_image}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    image
    Run Keyword If    ${has_image}    Log    Banner图片: ${banner_item['image']}
    
    ${has_url}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    url
    Run Keyword If    ${has_url}    Log    Banner链接: ${banner_item['url']}
    
    ${has_type}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    type
    Run Keyword If    ${has_type}    Log    Banner类型: ${banner_item['type']}
    
    ${has_position}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    position
    Run Keyword If    ${has_position}    Log    Banner位置: ${banner_item['position']}
    
    ${has_priority}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${banner_item}    priority
    Run Keyword If    ${has_priority}    Log    Banner优先级: ${banner_item['priority']}
