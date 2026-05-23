*** Settings ***
Documentation    市场盘口数据接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取市场盘口数据
    [Documentation]    验证市场盘口数据接口功能
    [Tags]    market
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/spot/market/public/plate    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证盘口数据列表结构
    Run Keyword If    isinstance($data, list)    验证盘口数据列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证盘口数据字典结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取市场盘口数据    /v1/spot/market/public/plate    ${response}

*** Keywords ***
验证盘口数据列表结构
    [Arguments]    ${plate_list}
    [Documentation]    验证盘口数据列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($plate_list, list)    盘口数据应该是列表格式
    
    # 记录列表长度
    ${length}=    Get Length    ${plate_list}
    Log    盘口数据列表包含 ${length} 个盘口
    
    # 如果列表不为空，验证第一个盘口的结构
    Run Keyword If    ${length} > 0    验证盘口数据项结构    ${plate_list[0]}

验证盘口数据字典结构
    [Arguments]    ${plate_dict}
    [Documentation]    验证盘口数据字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($plate_dict, dict)    盘口数据应该是字典格式
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${plate_dict}
    ${count}=    Get Length    ${keys}
    Log    盘口数据字典包含 ${count} 个字段
    
    # 记录字典内容
    Log    盘口数据字典内容: ${plate_dict}
    
    # 检查常见的盘口数据字段
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_dict}    symbol
    Run Keyword If    ${has_symbol}    Log    交易对符号: ${plate_dict['symbol']}
    
    ${has_bids}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_dict}    bids
    Run Keyword If    ${has_bids}    验证买盘数据    ${plate_dict['bids']}
    
    ${has_asks}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_dict}    asks
    Run Keyword If    ${has_asks}    验证卖盘数据    ${plate_dict['asks']}

验证盘口数据项结构
    [Arguments]    ${plate_item}
    [Documentation]    验证单个盘口数据的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($plate_item, dict)    盘口数据项应该是字典格式
    
    # 记录盘口数据项内容
    Log    盘口数据项内容: ${plate_item}
    
    # 检查常见字段
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_item}    symbol
    Run Keyword If    ${has_symbol}    Log    交易对符号: ${plate_item['symbol']}
    
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_item}    timestamp
    Run Keyword If    ${has_timestamp}    Log    时间戳: ${plate_item['timestamp']}
    
    ${has_bids}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_item}    bids
    Run Keyword If    ${has_bids}    验证买盘数据    ${plate_item['bids']}
    
    ${has_asks}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${plate_item}    asks
    Run Keyword If    ${has_asks}    验证卖盘数据    ${plate_item['asks']}

验证买盘数据
    [Arguments]    ${bids}
    [Documentation]    验证买盘数据结构
    
    # 验证买盘数据是列表
    Should Be True    isinstance($bids, list)    买盘数据应该是列表格式
    
    ${bids_length}=    Get Length    ${bids}
    Log    买盘数据包含 ${bids_length} 个价位
    
    # 如果买盘不为空，验证第一个买盘项
    Run Keyword If    ${bids_length} > 0    验证盘口价位数据    ${bids[0]}    买盘

验证卖盘数据
    [Arguments]    ${asks}
    [Documentation]    验证卖盘数据结构
    
    # 验证卖盘数据是列表
    Should Be True    isinstance($asks, list)    卖盘数据应该是列表格式
    
    ${asks_length}=    Get Length    ${asks}
    Log    卖盘数据包含 ${asks_length} 个价位
    
    # 如果卖盘不为空，验证第一个卖盘项
    Run Keyword If    ${asks_length} > 0    验证盘口价位数据    ${asks[0]}    卖盘

验证盘口价位数据
    [Arguments]    ${price_level}    ${side}
    [Documentation]    验证单个价位数据结构
    
    # 验证价位数据是列表（通常包含价格和数量）
    Should Be True    isinstance($price_level, list)    ${side}价位数据应该是列表格式
    
    ${level_length}=    Get Length    ${price_level}
    Log    ${side}价位数据包含 ${level_length} 个元素
    
    # 通常盘口数据包含[价格, 数量]两个元素
    Run Keyword If    ${level_length} >= 2    Log    ${side}价格: ${price_level[0]}, 数量: ${price_level[1]}