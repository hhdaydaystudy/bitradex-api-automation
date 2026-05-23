*** Settings ***
Documentation    市场服务器时间接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取市场服务器时间
    [Documentation]    验证市场服务器时间接口功能
    [Tags]    market
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/spot/market/public/time    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (int, str, dict))    响应数据应该是整数、字符串或字典格式
    
    # 验证时间数据
    验证时间数据    ${data}
    
    # 记录测试简报
    本次测试简报    获取市场服务器时间    /v1/spot/market/public/time    ${response}

*** Keywords ***
验证时间数据
    [Arguments]    ${time_data}
    [Documentation]    验证时间数据的格式和有效性
    
    # 如果是整数，验证时间戳格式
    Run Keyword If    isinstance($time_data, int)    验证时间戳格式    ${time_data}
    
    # 如果是字符串，验证时间字符串格式
    Run Keyword If    isinstance($time_data, str)    验证时间字符串格式    ${time_data}
    
    # 如果是字典，验证时间字典结构
    Run Keyword If    isinstance($time_data, dict)    验证时间字典结构    ${time_data}

验证时间戳格式
    [Arguments]    ${timestamp}
    [Documentation]    验证时间戳的格式和有效性
    
    # 验证时间戳是正整数
    Should Be True    ${timestamp} > 0    时间戳应该是正整数
    
    # 验证时间戳长度（通常是10位秒级或13位毫秒级）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${length}=    Get Length    ${timestamp_str}
    Should Be True    ${length} == 10 or ${length} == 13    时间戳长度应该是10位或13位
    
    Log    服务器时间戳: ${timestamp}
    
    # 如果是13位毫秒级时间戳，转换为可读格式
    Run Keyword If    ${length} == 13    转换毫秒时间戳    ${timestamp}
    # 如果是10位秒级时间戳，转换为可读格式
    Run Keyword If    ${length} == 10    转换秒级时间戳    ${timestamp}

验证时间字符串格式
    [Arguments]    ${time_string}
    [Documentation]    验证时间字符串的格式
    
    # 记录时间字符串
    Log    服务器时间字符串: ${time_string}
    
    # 验证字符串不为空
    Should Not Be Empty    ${time_string}    时间字符串不应为空
    
    # 检查是否包含常见的时间格式特征
    ${has_colon}=    Run Keyword And Return Status    Should Contain    ${time_string}    :
    ${has_dash}=    Run Keyword And Return Status    Should Contain    ${time_string}    -
    ${has_space}=    Run Keyword And Return Status    Should Contain    ${time_string}    ${SPACE}
    
    Run Keyword If    ${has_colon} or ${has_dash} or ${has_space}    Log    检测到标准时间格式特征
    
    # 尝试解析为数字（可能是字符串形式的时间戳）
    ${is_numeric}=    Run Keyword And Return Status    Convert To Integer    ${time_string}
    Run Keyword If    ${is_numeric}    Log    时间字符串可转换为数字: ${time_string}

验证时间字典结构
    [Arguments]    ${time_dict}
    [Documentation]    验证时间字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($time_dict, dict)    时间数据应该是字典格式
    
    # 记录字典内容
    Log    时间字典内容: ${time_dict}
    
    # 检查常见的时间字段
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${time_dict}    timestamp
    Run Keyword If    ${has_timestamp}    验证时间戳格式    ${time_dict['timestamp']}
    
    ${has_time}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${time_dict}    time
    Run Keyword If    ${has_time}    Log    时间字段: ${time_dict['time']}
    
    ${has_server_time}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${time_dict}    serverTime
    Run Keyword If    ${has_server_time}    验证时间戳格式    ${time_dict['serverTime']}
    
    ${has_current_time}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${time_dict}    currentTime
    Run Keyword If    ${has_current_time}    Log    当前时间: ${time_dict['currentTime']}
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${time_dict}
    ${count}=    Get Length    ${keys}
    Log    时间字典包含 ${count} 个字段: ${keys}

转换毫秒时间戳
    [Arguments]    ${milliseconds}
    [Documentation]    转换毫秒级时间戳为可读格式
    
    # 转换为秒级时间戳
    ${seconds}=    Evaluate    ${milliseconds} // 1000
    Log    毫秒时间戳 ${milliseconds} 对应秒级时间戳: ${seconds}
    
    # 使用Python的datetime模块转换
    ${readable_time}=    Evaluate    __import__('datetime').datetime.fromtimestamp(${seconds}).strftime('%Y-%m-%d %H:%M:%S')
    Log    可读时间格式: ${readable_time}

转换秒级时间戳
    [Arguments]    ${seconds}
    [Documentation]    转换秒级时间戳为可读格式
    
    Log    秒级时间戳: ${seconds}
    
    # 使用Python的datetime模块转换
    ${readable_time}=    Evaluate    __import__('datetime').datetime.fromtimestamp(${seconds}).strftime('%Y-%m-%d %H:%M:%S')
    Log    可读时间格式: ${readable_time}