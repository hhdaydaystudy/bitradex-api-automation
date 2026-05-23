*** Settings ***
Documentation    期货U本位Tickers接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位Tickers数据
    [Documentation]    验证期货U本位Tickers接口功能
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/tickers    headers=${headers}    params=isPredict=true&isDelivery=true
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${tickers_list}=    Set Variable    ${response.json()['data']}
    FOR    ${ticker}    IN    @{tickers_list}
        验证Ticker数据结构    ${ticker}
    END

获取期货U本位Tickers数据_仅预测
    [Documentation]    验证期货U本位Tickers接口功能（仅预测交易对）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/tickers    headers=${headers}    params=isPredict=true&isDelivery=false
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${tickers_list}=    Set Variable    ${response.json()['data']}
    FOR    ${ticker}    IN    @{tickers_list}
        验证Ticker数据结构    ${ticker}
    END

获取期货U本位Tickers数据_仅交割
    [Documentation]    验证期货U本位Tickers接口功能（仅交割交易对）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/tickers    headers=${headers}    params=isPredict=false&isDelivery=true
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${tickers_list}=    Set Variable    ${response.json()['data']}
    FOR    ${ticker}    IN    @{tickers_list}
        验证Ticker数据结构    ${ticker}
    END

*** Keywords ***
验证Ticker数据结构
    [Arguments]    ${ticker}
    [Documentation]    验证单个Ticker数据的结构和格式
    
    # 验证必需字段存在
    Should Contain    ${ticker}    t    # 时间戳
    Should Contain    ${ticker}    s    # 交易对符号
    Should Contain    ${ticker}    c    # 最新价格
    Should Contain    ${ticker}    h    # 24小时最高价
    Should Contain    ${ticker}    l    # 24小时最低价
    Should Contain    ${ticker}    a    # 24小时成交额
    Should Contain    ${ticker}    v    # 24小时成交量
    Should Contain    ${ticker}    o    # 24小时开盘价
    Should Contain    ${ticker}    r    # 24小时涨跌幅
    
    # 验证时间戳格式
    验证Ticker时间戳格式    ${ticker['t']}
    
    # 验证交易对符号格式
    验证交易对符号格式    ${ticker['s']}
    
    # 验证价格字段格式（可能为字符串或数字）
    验证价格字段格式    ${ticker['c']}    最新价格
    验证价格字段格式    ${ticker['h']}    最高价
    验证价格字段格式    ${ticker['l']}    最低价
    验证价格字段格式    ${ticker['o']}    开盘价
    
    # 验证成交量和成交额格式（可能为字符串或数字）
    验证数量字段格式    ${ticker['a']}    成交额
    验证数量字段格式    ${ticker['v']}    成交量
    
    # 验证涨跌幅格式
    验证涨跌幅格式    ${ticker['r']}

验证Ticker时间戳格式
    [Arguments]    ${timestamp}
    [Documentation]    验证Ticker时间戳格式
    
    # 验证时间戳是整数
    Should Be True    isinstance(${timestamp}, int)    时间戳应该是整数
    
    # 验证时间戳大于0
    Should Be True    ${timestamp} > 0    时间戳应该大于0
    
    # 验证时间戳长度（13位毫秒时间戳）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${timestamp_length}=    Get Length    ${timestamp_str}
    Should Be True    ${timestamp_length} >= 10    时间戳长度应该至少10位

验证交易对符号格式
    [Arguments]    ${symbol}
    [Documentation]    验证交易对符号格式
    
    # 验证符号是字符串
    Should Be String    ${symbol}
    
    # 验证符号不为空
    Should Not Be Empty    ${symbol}
    
    # 验证符号包含下划线（期货交易对格式：base_quote）
    Should Contain    ${symbol}    _

验证价格字段格式
    [Arguments]    ${price}    ${field_name}
    [Documentation]    验证价格字段格式
    
    # 价格可能为字符串"0"或数字0，或者正常的价格值
    ${price_type}=    Evaluate    type(${price}).__name__
    Should Be True    '${price_type}' in ['str', 'int', 'float']    ${field_name}应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${price_type}' == 'str'    Should Be True    ${price}.replace('.', '').replace('-', '').isdigit() or ${price} == '0'    ${field_name}字符串应该是有效数字格式

验证数量字段格式
    [Arguments]    ${amount}    ${field_name}
    [Documentation]    验证数量字段格式
    
    # 数量可能为字符串"0"或数字0，或者正常的数量值
    ${amount_type}=    Evaluate    type(${amount}).__name__
    Should Be True    '${amount_type}' in ['str', 'int', 'float']    ${field_name}应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${amount_type}' == 'str'    Should Be True    ${amount}.replace('.', '').isdigit() or ${amount} == '0'    ${field_name}字符串应该是有效数字格式

验证涨跌幅格式
    [Arguments]    ${rate}
    [Documentation]    验证涨跌幅格式
    
    # 涨跌幅可能为字符串或数字
    ${rate_type}=    Evaluate    type(${rate}).__name__
    Should Be True    '${rate_type}' in ['str', 'int', 'float']    涨跌幅应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${rate_type}' == 'str'    Should Be True    ${rate}.replace('.', '').replace('-', '').isdigit() or ${rate} == '0'    涨跌幅字符串应该是有效数字格式