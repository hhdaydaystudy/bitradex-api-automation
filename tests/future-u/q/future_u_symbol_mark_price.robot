*** Settings ***
Documentation    期货U本位单个交易对标记价格接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位符号标记价格_正常请求
    [Documentation]    验证期货U本位单个交易对标记价格接口功能
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-mark-price?symbol=btc_usdt    headers=${headers}
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    ${response_data}=    Get From Dictionary    ${response.json()}    data
    Should Not Be Empty    ${response_data}    响应数据不应为空
    
    # 验证数据是字典格式
    Should Be True    isinstance($response_data, dict)    标记价格数据应该是字典格式
    
    # 验证标记价格数据结构
    验证期货符号标记价格结构    ${response_data}    btc_usdt
    
    # 记录测试简报
    本次测试简报    获取期货U本位符号标记价格_正常请求    /v1/future-u/market/public/q/symbol-mark-price?symbol=btc_usdt    ${response}

获取期货U本位符号标记价格_ETH交易对
    [Documentation]    验证期货U本位ETH交易对标记价格接口功能
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-mark-price?symbol=eth_usdt    headers=${headers}
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    ${response_data}=    Get From Dictionary    ${response.json()}    data
    Should Not Be Empty    ${response_data}    响应数据不应为空
    
    # 验证数据是字典格式
    Should Be True    isinstance($response_data, dict)    标记价格数据应该是字典格式
    
    # 验证标记价格数据结构
    验证期货符号标记价格结构    ${response_data}    eth_usdt
    
    # 记录测试简报
    本次测试简报    获取期货U本位符号标记价格_ETH交易对    /v1/future-u/market/public/q/symbol-mark-price?symbol=eth_usdt    ${response}

获取期货U本位符号标记价格_无效交易对
    [Documentation]    验证期货U本位标记价格接口对无效交易对的处理
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-mark-price?symbol=invalid_symbol    headers=${headers}
    
    # 验证HTTP状态码为200（API返回业务错误码）
    Should Be Equal As Integers    ${response.status_code}    200    HTTP状态码应为200
    
    # 验证响应数据结构
    ${response_data}=    Get From Dictionary    ${response.json()}    data
    ${code}=    Get From Dictionary    ${response.json()}    code
    ${msg}=    Get From Dictionary    ${response.json()}    msg
    
    # 验证业务错误码
    Should Be Equal As Integers    ${code}    1    业务错误码应为1
    Should Be Equal As Strings    ${msg}    failure    错误消息应为failure
    Should Be Equal    ${response_data}    ${None}    错误情况下data应为null
    
    # 记录测试简报
    本次测试简报    获取期货U本位符号标记价格_无效交易对    /v1/future-u/market/public/q/symbol-mark-price?symbol=invalid_symbol    ${response}

获取期货U本位符号标记价格_缺少参数
    [Documentation]    验证期货U本位标记价格接口对缺少参数的处理
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-mark-price    headers=${headers}
    
    # 验证HTTP状态码为200（API返回业务错误码）
    Should Be Equal As Integers    ${response.status_code}    200    HTTP状态码应为200
    
    # 验证响应数据结构
    ${response_data}=    Get From Dictionary    ${response.json()}    data
    ${code}=    Get From Dictionary    ${response.json()}    code
    ${msg}=    Get From Dictionary    ${response.json()}    msg
    
    # 验证业务错误码
    Should Be Equal As Integers    ${code}    1    业务错误码应为1
    Should Be Equal As Strings    ${msg}    failure    错误消息应为failure
    Should Be Equal    ${response_data}    ${None}    错误情况下data应为null
    
    # 记录测试简报
    本次测试简报    获取期货U本位符号标记价格_缺少参数    /v1/future-u/market/public/q/symbol-mark-price    ${response}

获取期货U本位符号标记价格_大写交易对错误
    [Documentation]    验证期货U本位标记价格接口对大写交易对的处理（应返回错误）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-mark-price?symbol=BTC_USDT    headers=${headers}
    
    # 验证HTTP状态码为200（API返回业务错误码）
    Should Be Equal As Integers    ${response.status_code}    200    HTTP状态码应为200
    
    # 验证响应数据结构
    ${response_data}=    Get From Dictionary    ${response.json()}    data
    ${code}=    Get From Dictionary    ${response.json()}    code
    ${msg}=    Get From Dictionary    ${response.json()}    msg
    
    # 验证业务错误码
    Should Be Equal As Integers    ${code}    1    业务错误码应为1
    Should Be Equal As Strings    ${msg}    failure    错误消息应为failure
    Should Be Equal    ${response_data}    ${None}    错误情况下data应为null
    
    # 记录测试简报
    本次测试简报    获取期货U本位符号标记价格_大写交易对错误    /v1/future-u/market/public/q/symbol-mark-price?symbol=BTC_USDT    ${response}

*** Keywords ***
验证期货符号标记价格结构
    [Documentation]    验证期货单个交易对标记价格的数据结构
    [Arguments]    ${mark_price_data}    ${expected_symbol}
    
    # 验证是字典格式
    Should Be True    isinstance($mark_price_data, dict)    标记价格数据应该是字典格式
    
    # 验证必需字段存在
    Dictionary Should Contain Key    ${mark_price_data}    s    标记价格数据应包含交易对符号字段(s)
    Dictionary Should Contain Key    ${mark_price_data}    p    标记价格数据应包含价格字段(p)
    Dictionary Should Contain Key    ${mark_price_data}    t    标记价格数据应包含时间戳字段(t)
    
    # 验证字段值
    验证符号标记价格交易对符号    ${mark_price_data}[s]    ${expected_symbol}
    验证符号标记价格价格    ${mark_price_data}[p]
    验证符号标记价格时间戳    ${mark_price_data}[t]

验证符号标记价格交易对符号
    [Documentation]    验证交易对符号格式
    [Arguments]    ${symbol}    ${expected_symbol}
    
    Should Be String    ${symbol}    交易对符号应该是字符串
    Should Not Be Empty    ${symbol}    交易对符号不应为空
    Should Match Regexp    ${symbol}    ^[A-Za-z0-9]+_[A-Za-z0-9]+$    交易对符号应符合格式要求（如btc_usdt或BTC_USDT）
    
    # 验证符号匹配（忽略大小写）
    ${symbol_lower}=    Convert To Lower Case    ${symbol}
    ${expected_lower}=    Convert To Lower Case    ${expected_symbol}
    Should Be Equal As Strings    ${symbol_lower}    ${expected_lower}    返回的交易对符号应与请求的符号匹配

验证符号标记价格价格
    [Documentation]    验证标记价格格式
    [Arguments]    ${price}
    
    Should Be String    ${price}    标记价格应该是字符串格式
    Should Not Be Empty    ${price}    标记价格不应为空
    Should Match Regexp    ${price}    ^\\d+(\\.\\d+)?$    标记价格应该是有效的数字格式
    
    # 验证价格为正数
    ${price_float}=    Convert To Number    ${price}
    Should Be True    ${price_float} > 0    标记价格应该大于0

验证符号标记价格时间戳
    [Documentation]    验证时间戳格式
    [Arguments]    ${timestamp}
    
    Should Be True    isinstance($timestamp, int)    时间戳应该是整数格式
    Should Be True    ${timestamp} > 0    时间戳应该大于0
    
    # 验证时间戳长度（毫秒级时间戳通常是13位）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${length}=    Get Length    ${timestamp_str}
    Should Be True    ${length} >= 10    时间戳长度应该合理（至少10位）
    
    # 验证时间戳的合理性（不应该是未来时间，也不应该太久远）
    ${current_time}=    Get Current Date    result_format=epoch    exclude_millis=False
    ${current_timestamp}=    Evaluate    int(${current_time} * 1000)
    ${time_diff}=    Evaluate    abs(${current_timestamp} - ${timestamp})
    Should Be True    ${time_diff} < 300000    时间戳应该在当前时间的5分钟内（考虑到网络延迟和时钟差异）