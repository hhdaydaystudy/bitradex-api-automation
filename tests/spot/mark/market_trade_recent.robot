*** Settings ***
Documentation    最近交易记录接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取最近交易记录
    [Documentation]    验证最近交易记录接口功能
    [Tags]    market
    
    # 设置查询参数
    &{params}=    Create Dictionary    symbol=btc_usdt    limit=30
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/spot/market/public/trade/recent    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证交易记录列表结构
    Run Keyword If    isinstance($data, list)    验证交易记录列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证交易记录字典结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取最近交易记录    /v1/spot/market/public/trade/recent    ${response}

*** Keywords ***
验证交易记录列表结构
    [Arguments]    ${trade_list}
    [Documentation]    验证交易记录列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($trade_list, list)    交易记录数据应该是列表格式
    
    ${list_length}=    Get Length    ${trade_list}
    Log    交易记录列表包含 ${list_length} 个交易记录
    
    # 如果列表不为空，验证第一个交易记录的结构
    Run Keyword If    ${list_length} > 0    验证交易记录项结构    ${trade_list[0]}

验证交易记录字典结构
    [Arguments]    ${trade_dict}
    [Documentation]    验证交易记录字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($trade_dict, dict)    交易记录数据应该是字典格式
    
    # 验证字典包含必要字段
    ${dict_keys}=    Get Dictionary Keys    ${trade_dict}
    Log    交易记录字典包含字段: ${dict_keys}
    
    # 检查常见的交易记录字段
    ${has_trades}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_dict}    trades
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_dict}    symbol
    ${has_count}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_dict}    count
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_dict}    timestamp
    
    Log    交易记录包含交易列表(trades): ${has_trades}
    Log    交易记录包含交易对(symbol): ${has_symbol}
    Log    交易记录包含数量(count): ${has_count}
    Log    交易记录包含时间戳(timestamp): ${has_timestamp}
    
    # 如果包含交易列表，验证交易列表结构
    Run Keyword If    ${has_trades}    验证交易记录列表结构    ${trade_dict['trades']}

验证交易记录项结构
    [Arguments]    ${trade_item}
    [Documentation]    验证单个交易记录的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($trade_item, dict)    交易记录项应该是字典格式
    
    # 记录交易记录项内容
    Log    交易记录项内容: ${trade_item}
    
    # 检查常见的交易记录字段
    ${has_id}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    id
    ${has_price}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    price
    ${has_qty}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    qty
    ${has_quoteQty}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    quoteQty
    ${has_time}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    time
    ${has_isBuyerMaker}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    isBuyerMaker
    ${has_side}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    side
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${trade_item}    symbol
    
    Log    交易记录包含ID(id): ${has_id}
    Log    交易记录包含价格(price): ${has_price}
    Log    交易记录包含数量(qty): ${has_qty}
    Log    交易记录包含计价数量(quoteQty): ${has_quoteQty}
    Log    交易记录包含时间(time): ${has_time}
    Log    交易记录包含买方标记(isBuyerMaker): ${has_isBuyerMaker}
    Log    交易记录包含方向(side): ${has_side}
    Log    交易记录包含交易对(symbol): ${has_symbol}
    
    # 验证具体字段值
    Run Keyword If    ${has_id}    验证交易ID    ${trade_item['id']}
    Run Keyword If    ${has_price}    验证交易价格    ${trade_item['price']}
    Run Keyword If    ${has_qty}    验证交易数量    ${trade_item['qty']}
    Run Keyword If    ${has_time}    验证交易时间    ${trade_item['time']}
    Run Keyword If    ${has_side}    验证交易方向    ${trade_item['side']}

验证交易ID
    [Arguments]    ${trade_id}
    [Documentation]    验证交易ID格式
    
    # 交易ID通常是数字或字符串
    Should Be True    isinstance($trade_id, (int, str))    交易ID应该是数字或字符串格式
    Log    交易ID: ${trade_id}

验证交易价格
    [Arguments]    ${price}
    [Documentation]    验证交易价格格式
    
    # 价格应该是数字格式
    Should Be True    isinstance($price, (int, float, str))    交易价格应该是数字格式
    Log    交易价格: ${price}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($price, str)    Should Be True    float($price) >= 0    价格应该是非负数

验证交易数量
    [Arguments]    ${qty}
    [Documentation]    验证交易数量格式
    
    # 数量应该是数字格式
    Should Be True    isinstance($qty, (int, float, str))    交易数量应该是数字格式
    Log    交易数量: ${qty}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($qty, str)    Should Be True    float($qty) > 0    数量应该是正数

验证交易时间
    [Arguments]    ${time}
    [Documentation]    验证交易时间格式
    
    # 时间通常是时间戳（整数）或时间字符串
    Should Be True    isinstance($time, (int, str))    交易时间应该是整数或字符串格式
    Log    交易时间: ${time}
    
    # 如果是整数，验证时间戳范围（10位或13位）
    Run Keyword If    isinstance($time, int)    验证时间戳范围    ${time}

验证交易方向
    [Arguments]    ${side}
    [Documentation]    验证交易方向值
    
    # 交易方向通常是 BUY 或 SELL
    Should Be True    isinstance($side, str)    交易方向应该是字符串格式
    Log    交易方向: ${side}
    
    # 验证方向值是否有效
    Should Be True    $side.upper() in ['BUY', 'SELL', 'buy', 'sell']    交易方向应该是BUY或SELL

验证时间戳范围
    [Arguments]    ${timestamp}
    [Documentation]    验证时间戳是否在合理范围内
    
    # 验证时间戳长度（10位秒级或13位毫秒级）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${length}=    Get Length    ${timestamp_str}
    Should Be True    ${length} == 10 or ${length} == 13    时间戳应该是10位或13位数字
    
    # 验证时间戳值是否合理（大于2020年1月1日）
    ${min_timestamp}=    Set Variable    1577836800    # 2020-01-01 00:00:00 UTC
    Run Keyword If    ${length} == 10    Should Be True    ${timestamp} > ${min_timestamp}    时间戳应该大于2020年
    Run Keyword If    ${length} == 13    Should Be True    ${timestamp} > ${min_timestamp * 1000}    时间戳应该大于2020年