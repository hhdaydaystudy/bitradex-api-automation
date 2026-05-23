*** Settings ***
Documentation    期货U本位标记价格接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位标记价格
    [Documentation]    验证期货U本位标记价格接口功能
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/mark-price    headers=${headers}
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Not Be Empty    ${data}    响应数据不应为空
    
    # 验证数据是列表格式
    Should Be True    isinstance($data, list)    标记价格数据应该是列表格式
    
    # 验证列表不为空
    ${length}=    Get Length    ${data}
    Should Be True    ${length} > 0    标记价格列表不应为空
    
    # 验证标记价格列表结构
    验证期货标记价格列表结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取期货U本位标记价格    /v1/future-u/market/public/q/mark-price    ${response}

*** Keywords ***
验证期货标记价格列表结构
    [Documentation]    验证期货标记价格列表的数据结构
    [Arguments]    ${mark_price_list}
    
    FOR    ${mark_price_item}    IN    @{mark_price_list}
        验证期货标记价格项结构    ${mark_price_item}
    END

验证期货标记价格项结构
    [Documentation]    验证单个标记价格项的数据结构
    [Arguments]    ${mark_price_item}
    
    # 验证是字典格式
    Should Be True    isinstance($mark_price_item, dict)    标记价格项应该是字典格式
    
    # 验证必需字段存在
    Dictionary Should Contain Key    ${mark_price_item}    s    标记价格项应包含交易对符号字段(s)
    Dictionary Should Contain Key    ${mark_price_item}    p    标记价格项应包含价格字段(p)
    Dictionary Should Contain Key    ${mark_price_item}    t    标记价格项应包含时间戳字段(t)
    
    # 验证字段值
    验证交易对符号    ${mark_price_item}[s]
    验证标记价格    ${mark_price_item}[p]
    验证时间戳    ${mark_price_item}[t]

验证交易对符号
    [Documentation]    验证交易对符号格式
    [Arguments]    ${symbol}
    
    Should Be String    ${symbol}    交易对符号应该是字符串
    Should Not Be Empty    ${symbol}    交易对符号不应为空
    Should Match Regexp    ${symbol}    ^[A-Za-z0-9]+_[A-Za-z0-9]+$    交易对符号应符合格式要求（如btc_usdt或BTC_USDT）

验证标记价格
    [Documentation]    验证标记价格格式
    [Arguments]    ${price}
    
    Should Be String    ${price}    标记价格应该是字符串格式
    Should Not Be Empty    ${price}    标记价格不应为空
    Should Match Regexp    ${price}    ^\\d+(\\.\\d+)?$    标记价格应该是有效的数字格式
    
    # 验证价格为正数
    ${price_float}=    Convert To Number    ${price}
    Should Be True    ${price_float} > 0    标记价格应该大于0

验证时间戳
    [Documentation]    验证时间戳格式
    [Arguments]    ${timestamp}
    
    Should Be True    isinstance($timestamp, int)    时间戳应该是整数格式
    Should Be True    ${timestamp} > 0    时间戳应该大于0
    
    # 验证时间戳长度（毫秒级时间戳通常是13位）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${length}=    Get Length    ${timestamp_str}
    Should Be True    ${length} >= 10    时间戳长度应该合理（至少10位）