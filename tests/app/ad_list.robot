*** Settings ***
Documentation    广告列表接口测试
Resource         ../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取广告列表
    [Documentation]    验证广告列表接口功能
    [Tags]    app
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/app/public/ad/list    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证广告项结构
    Run Keyword If    isinstance($data, list)    验证广告列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证广告字典结构    ${data}
    
    # 记录测试简报
    Log    获取广告列表 /v1/app/public/ad/list status=${response.status_code}

*** Keywords ***
验证广告列表结构
    [Arguments]    ${ad_list}
    [Documentation]    验证广告列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($ad_list, list)    广告数据应该是列表格式
    
    # 记录列表长度
    ${length}=    Get Length    ${ad_list}
    Log    广告列表包含 ${length} 个广告项
    
    # 如果列表不为空，验证第一个广告项的结构
    Run Keyword If    ${length} > 0    验证广告项结构    ${ad_list[0]}

验证广告字典结构
    [Arguments]    ${ad_dict}
    [Documentation]    验证广告字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($ad_dict, dict)    广告数据应该是字典格式
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${ad_dict}
    ${count}=    Get Length    ${keys}
    Log    广告字典包含 ${count} 个字段
    
    # 记录所有键
    Log    广告字典包含的字段: ${keys}

验证广告项结构
    [Arguments]    ${ad_item}
    [Documentation]    验证单个广告项的数据结构
    
    # 验证广告项是字典类型
    Should Be True    isinstance($ad_item, dict)    广告项应该是字典格式
    
    # 记录广告项结构
    Log    广告项数据结构: ${ad_item}
    
    # 获取广告项的字段
    ${keys}=    Get Dictionary Keys    ${ad_item}
    ${count}=    Get Length    ${keys}
    Log    广告项包含 ${count} 个字段: ${keys}
    
    # 验证常见字段（如果存在）
    ${has_id}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${ad_item}    id
    Run Keyword If    ${has_id}    Log    广告ID: ${ad_item['id']}
    
    ${has_title}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${ad_item}    title
    Run Keyword If    ${has_title}    Log    广告标题: ${ad_item['title']}
    
    ${has_url}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${ad_item}    url
    Run Keyword If    ${has_url}    Log    广告链接: ${ad_item['url']}
    
    ${has_type}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${ad_item}    type
    Run Keyword If    ${has_type}    Log    广告类型: ${ad_item['type']}
