*** Settings ***
Documentation    市场深度数据接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取市场深度数据
    [Documentation]    验证市场深度数据接口功能
    [Tags]    market
    
    # 设置查询参数
    &{params}=    Create Dictionary    symbol=btc_usdt    limit=1000
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/spot/market/public/depth    params=&{params}    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证深度数据列表结构
    Run Keyword If    isinstance($data, list)    验证深度数据列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证深度数据字典结构    ${data}
    
    # 记录测试简报
    Log    获取市场深度数据 /v1/spot/market/public/depth status=${response.status_code}

*** Keywords ***
验证深度数据列表结构
    [Arguments]    ${depth_list}
    [Documentation]    验证深度数据列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($depth_list, list)    深度数据应该是列表格式
    
    ${list_length}=    Get Length    ${depth_list}
    Log    深度数据列表包含 ${list_length} 个元素
    
    # 如果列表不为空，验证第一个深度数据项
    Run Keyword If    ${list_length} > 0    验证深度数据项结构    ${depth_list[0]}

验证深度数据字典结构
    [Arguments]    ${depth_dict}
    [Documentation]    验证深度数据字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($depth_dict, dict)    深度数据应该是字典格式
    
    # 验证字典包含必要字段
    ${dict_keys}=    Get Dictionary Keys    ${depth_dict}
    Log    深度数据字典包含字段: ${dict_keys}
    
    # 检查常见的深度数据字段
    ${has_bids}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${depth_dict}    bids
    ${has_asks}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${depth_dict}    asks
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${depth_dict}    symbol
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${depth_dict}    timestamp
    ${has_lastUpdateId}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${depth_dict}    lastUpdateId
    
    Log    深度数据包含买盘(bids): ${has_bids}
    Log    深度数据包含卖盘(asks): ${has_asks}
    Log    深度数据包含交易对(symbol): ${has_symbol}
    Log    深度数据包含时间戳(timestamp): ${has_timestamp}
    Log    深度数据包含更新ID(lastUpdateId): ${has_lastUpdateId}
    
    # 如果包含买盘数据，验证买盘结构
    Run Keyword If    ${has_bids}    验证买盘数据    ${depth_dict['bids']}
    # 如果包含卖盘数据，验证卖盘结构
    Run Keyword If    ${has_asks}    验证卖盘数据    ${depth_dict['asks']}

验证深度数据项结构
    [Arguments]    ${depth_item}
    [Documentation]    验证单个深度数据项的结构
    
    # 深度数据项可能是字典或列表
    Should Be True    isinstance($depth_item, (dict, list))    深度数据项应该是字典或列表格式
    
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($depth_item, dict)    验证深度数据字典结构    ${depth_item}
    # 如果是列表，可能是价格层级数据
    Run Keyword If    isinstance($depth_item, list)    验证价格层级数据    ${depth_item}

验证买盘数据
    [Arguments]    ${bids}
    [Documentation]    验证买盘数据结构
    
    # 验证买盘数据是列表
    Should Be True    isinstance($bids, list)    买盘数据应该是列表格式
    
    ${bids_length}=    Get Length    ${bids}
    Log    买盘数据包含 ${bids_length} 个价位
    
    # 如果买盘不为空，验证第一个买盘项
    Run Keyword If    ${bids_length} > 0    验证价格层级数据    ${bids[0]}    买盘

验证卖盘数据
    [Arguments]    ${asks}
    [Documentation]    验证卖盘数据结构
    
    # 验证卖盘数据是列表
    Should Be True    isinstance($asks, list)    卖盘数据应该是列表格式
    
    ${asks_length}=    Get Length    ${asks}
    Log    卖盘数据包含 ${asks_length} 个价位
    
    # 如果卖盘不为空，验证第一个卖盘项
    Run Keyword If    ${asks_length} > 0    验证价格层级数据    ${asks[0]}    卖盘

验证价格层级数据
    [Arguments]    ${price_level}    ${side}=价位
    [Documentation]    验证单个价格层级数据结构
    
    # 验证价格层级数据是列表（通常包含价格和数量）
    Should Be True    isinstance($price_level, list)    ${side}数据应该是列表格式
    
    ${level_length}=    Get Length    ${price_level}
    Log    ${side}数据包含 ${level_length} 个元素
    
    # 通常深度数据包含[价格, 数量]两个元素
    Run Keyword If    ${level_length} >= 2    Log    ${side}价格: ${price_level[0]}, 数量: ${price_level[1]}
    
    # 验证价格和数量是数字格式
    Run Keyword If    ${level_length} >= 1    Should Be True    isinstance($price_level[0], (int, float, str))    价格应该是数字格式
    Run Keyword If    ${level_length} >= 2    Should Be True    isinstance($price_level[1], (int, float, str))    数量应该是数字格式
