*** Settings ***
Documentation    货币价格转换接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取货币价格转换
    [Documentation]    验证货币价格转换接口功能
    [Tags]    spot
    
    # 设置查询参数
    &{params}=    Create Dictionary    converts=usd,btc,usdt
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/spot/balance/public/price/currency/convert    params=&{params}    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证价格转换列表结构
    Run Keyword If    isinstance($data, list)    验证价格转换列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证价格转换字典结构    ${data}
    
    # 记录测试简报
    Log    获取货币价格转换 /v1/spot/balance/public/price/currency/convert status=${response.status_code}

获取单一货币价格转换
    [Documentation]    验证单一货币价格转换接口功能
    [Tags]    spot
    
    # 设置查询参数 - 只转换USD
    &{params}=    Create Dictionary    converts=usd
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/spot/balance/public/price/currency/convert    params=&{params}    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证价格转换列表结构
    Run Keyword If    isinstance($data, list)    验证价格转换列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证价格转换字典结构    ${data}
    
    # 记录测试简报
    Log    获取单一货币价格转换 /v1/spot/balance/public/price/currency/convert status=${response.status_code}

*** Keywords ***
验证价格转换列表结构
    [Arguments]    ${convert_list}
    [Documentation]    验证价格转换列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($convert_list, list)    价格转换数据应该是列表格式
    
    ${list_length}=    Get Length    ${convert_list}
    Log    价格转换列表包含 ${list_length} 种货币
    
    # 如果列表不为空，验证第一个转换项的结构
    Run Keyword If    ${list_length} > 0    验证价格转换项结构    ${convert_list[0]}

验证价格转换字典结构
    [Arguments]    ${convert_dict}
    [Documentation]    验证价格转换字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($convert_dict, dict)    价格转换数据应该是字典格式
    
    # 验证字典包含必要字段
    ${dict_keys}=    Get Dictionary Keys    ${convert_dict}
    Log    价格转换字典包含字段: ${dict_keys}
    
    # 检查常见的价格转换字段
    ${has_rates}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_dict}    rates
    ${has_base}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_dict}    base
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_dict}    timestamp
    ${has_date}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_dict}    date
    ${has_success}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_dict}    success
    
    Log    价格转换包含汇率(rates): ${has_rates}
    Log    价格转换包含基础货币(base): ${has_base}
    Log    价格转换包含时间戳(timestamp): ${has_timestamp}
    Log    价格转换包含日期(date): ${has_date}
    Log    价格转换包含成功标记(success): ${has_success}
    
    # 如果包含汇率，验证汇率结构
    Run Keyword If    ${has_rates}    验证汇率结构    ${convert_dict['rates']}
    
    # 验证基础货币
    Run Keyword If    ${has_base}    验证基础货币    ${convert_dict['base']}
    
    # 验证成功标记
    Run Keyword If    ${has_success}    验证成功标记    ${convert_dict['success']}

验证价格转换项结构
    [Arguments]    ${convert_item}
    [Documentation]    验证单个价格转换项的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($convert_item, dict)    价格转换项应该是字典格式
    
    # 记录转换项内容
    Log    价格转换项内容: ${convert_item}
    
    # 检查常见的转换项字段
    ${has_currency}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    currency
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    symbol
    ${has_rate}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    rate
    ${has_price}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    price
    ${has_value}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    value
    ${has_amount}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    amount
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    timestamp
    ${has_lastUpdate}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${convert_item}    lastUpdate
    
    Log    转换项包含货币(currency): ${has_currency}
    Log    转换项包含符号(symbol): ${has_symbol}
    Log    转换项包含汇率(rate): ${has_rate}
    Log    转换项包含价格(price): ${has_price}
    Log    转换项包含价值(value): ${has_value}
    Log    转换项包含数量(amount): ${has_amount}
    Log    转换项包含时间戳(timestamp): ${has_timestamp}
    Log    转换项包含最后更新(lastUpdate): ${has_lastUpdate}
    
    # 验证具体字段值
    Run Keyword If    ${has_currency}    验证货币代码    ${convert_item['currency']}
    Run Keyword If    ${has_symbol}    验证货币符号    ${convert_item['symbol']}
    Run Keyword If    ${has_rate}    验证汇率值    ${convert_item['rate']}
    Run Keyword If    ${has_price}    验证价格值    ${convert_item['price']}
    Run Keyword If    ${has_value}    验证价值    ${convert_item['value']}
    Run Keyword If    ${has_amount}    验证数量    ${convert_item['amount']}
    Run Keyword If    ${has_timestamp}    验证时间戳    ${convert_item['timestamp']}

验证汇率结构
    [Arguments]    ${rates}
    [Documentation]    验证汇率数据结构
    
    # 汇率应该是字典格式
    Should Be True    isinstance($rates, dict)    汇率数据应该是字典格式
    
    ${rates_keys}=    Get Dictionary Keys    ${rates}
    Log    汇率包含货币: ${rates_keys}
    
    # 验证每个汇率值
    FOR    ${currency}    IN    @{rates_keys}
        ${rate_value}=    Get From Dictionary    ${rates}    ${currency}
        验证汇率值    ${rate_value}
        Log    ${currency} 汇率: ${rate_value}
    END

验证货币代码
    [Arguments]    ${currency}
    [Documentation]    验证货币代码格式
    
    # 货币代码应该是字符串
    Should Be True    isinstance($currency, str)    货币代码应该是字符串格式
    Should Not Be Empty    ${currency}    货币代码不应该为空
    # 货币代码通常是大写字母
    ${upper_currency}=    Convert To Upper Case    ${currency}
    Should Be Equal    ${currency}    ${upper_currency}    货币代码应该是大写格式
    Log    货币代码: ${currency}

验证货币符号
    [Arguments]    ${symbol}
    [Documentation]    验证货币符号格式
    
    # 货币符号应该是字符串
    Should Be True    isinstance($symbol, str)    货币符号应该是字符串格式
    Should Not Be Empty    ${symbol}    货币符号不应该为空
    Log    货币符号: ${symbol}

验证汇率值
    [Arguments]    ${rate}
    [Documentation]    验证汇率值格式
    
    # 汇率应该是数字格式
    Should Be True    isinstance($rate, (int, float, str))    汇率应该是数字格式
    Log    汇率值: ${rate}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($rate, str)    Should Be True    float($rate) > 0    汇率应该是正数

验证价格值
    [Arguments]    ${price}
    [Documentation]    验证价格值格式
    
    # 价格应该是数字格式
    Should Be True    isinstance($price, (int, float, str))    价格应该是数字格式
    Log    价格值: ${price}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($price, str)    Should Be True    float($price) >= 0    价格应该是非负数

验证价值
    [Arguments]    ${value}
    [Documentation]    验证价值格式
    
    # 价值应该是数字格式
    Should Be True    isinstance($value, (int, float, str))    价值应该是数字格式
    Log    价值: ${value}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($value, str)    Should Be True    float($value) >= 0    价值应该是非负数

验证数量
    [Arguments]    ${amount}
    [Documentation]    验证数量格式
    
    # 数量应该是数字格式
    Should Be True    isinstance($amount, (int, float, str))    数量应该是数字格式
    Log    数量: ${amount}
    
    # 如果是字符串，尝试转换为浮点数验证
    Run Keyword If    isinstance($amount, str)    Should Be True    float($amount) >= 0    数量应该是非负数

验证基础货币
    [Arguments]    ${base}
    [Documentation]    验证基础货币格式
    
    # 基础货币应该是字符串
    Should Be True    isinstance($base, str)    基础货币应该是字符串格式
    Should Not Be Empty    ${base}    基础货币不应该为空
    Log    基础货币: ${base}

验证成功标记
    [Arguments]    ${success}
    [Documentation]    验证成功标记格式
    
    # 成功标记应该是布尔值
    Should Be True    isinstance($success, bool)    成功标记应该是布尔值格式
    Log    成功标记: ${success}

验证时间戳
    [Arguments]    ${timestamp}
    [Documentation]    验证时间戳格式
    
    # 时间戳通常是整数或字符串
    Should Be True    isinstance($timestamp, (int, str))    时间戳应该是整数或字符串格式
    Log    时间戳: ${timestamp}
    
    # 如果是整数，验证时间戳范围（10位或13位）
    Run Keyword If    isinstance($timestamp, int)    验证时间戳范围    ${timestamp}

验证时间戳范围
    [Arguments]    ${timestamp}
    [Documentation]    验证时间戳的有效范围
    
    # 转换为字符串以检查长度
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${timestamp_length}=    Get Length    ${timestamp_str}
    
    # 时间戳应该是10位（秒）或13位（毫秒）
    Should Be True    ${timestamp_length} == 10 or ${timestamp_length} == 13    时间戳应该是10位或13位数字
    
    # 验证时间戳是正数
    Should Be True    ${timestamp} > 0    时间戳应该是正数
    
    Log    时间戳长度: ${timestamp_length}位
