*** Settings ***
Documentation    期货U本位单个Ticker接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位单个Ticker数据_BTC
    [Documentation]    验证期货U本位单个Ticker接口功能（BTC交易对）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/ticker    headers=${headers}    params=symbol=btc_usdt
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${ticker_data}=    Set Variable    ${response.json()['data']}
    验证单个Ticker数据结构    ${ticker_data}
    
    # 验证交易对符号正确
    Should Be Equal    ${ticker_data['s']}    btc_usdt

获取期货U本位单个Ticker数据_ETH
    [Documentation]    验证期货U本位单个Ticker接口功能（ETH交易对）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/ticker    headers=${headers}    params=symbol=eth_usdt
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${ticker_data}=    Set Variable    ${response.json()['data']}
    验证单个Ticker数据结构    ${ticker_data}
    
    # 验证交易对符号正确
    Should Be Equal    ${ticker_data['s']}    eth_usdt

获取期货U本位单个Ticker数据_SOL
    [Documentation]    验证期货U本位单个Ticker接口功能（SOL交易对）
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求
    ${response}=    发送GET请求    /v1/future-u/market/public/q/ticker    headers=${headers}    params=symbol=sol_usdt
    
    # 验证接口响应成功
    验证接口响应成功    ${response}
    
    # 验证响应数据不为空
    Should Not Be Empty    ${response.json()['data']}
    
    # 验证数据结构
    ${ticker_data}=    Set Variable    ${response.json()['data']}
    验证单个Ticker数据结构    ${ticker_data}
    
    # 验证交易对符号正确
    Should Be Equal    ${ticker_data['s']}    sol_usdt

获取期货U本位单个Ticker数据_无效交易对
    [Documentation]    验证期货U本位单个Ticker接口对无效交易对的处理
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求（使用无效的交易对）
    ${response}=    发送GET请求    /v1/future-u/market/public/q/ticker    headers=${headers}    params=symbol=invalid_symbol
    
    # 验证接口响应（可能返回错误或空数据）
    Should Be Equal As Integers    ${response.status_code}    200
    
    # 验证响应结构
    Should Contain    ${response.json()}    code
    Should Contain    ${response.json()}    msg

获取期货U本位单个Ticker数据_缺少参数
    [Documentation]    验证期货U本位单个Ticker接口对缺少symbol参数的处理
    [Tags]    future-u
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送GET请求（不提供symbol参数）
    ${response}=    发送GET请求    /v1/future-u/market/public/q/ticker    headers=${headers}
    
    # 验证接口响应（应该返回错误）
    Should Be Equal As Integers    ${response.status_code}    200
    
    # 验证响应结构
    Should Contain    ${response.json()}    code
    Should Contain    ${response.json()}    msg

*** Keywords ***
验证单个Ticker数据结构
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
    验证单个Ticker时间戳格式    ${ticker['t']}
    
    # 验证交易对符号格式
    验证单个Ticker交易对符号格式    ${ticker['s']}
    
    # 验证价格字段格式（可能为字符串或数字）
    验证单个Ticker价格字段格式    ${ticker['c']}    最新价格
    验证单个Ticker价格字段格式    ${ticker['h']}    最高价
    验证单个Ticker价格字段格式    ${ticker['l']}    最低价
    验证单个Ticker价格字段格式    ${ticker['o']}    开盘价
    
    # 验证成交量和成交额格式（可能为字符串或数字）
    验证单个Ticker数量字段格式    ${ticker['a']}    成交额
    验证单个Ticker数量字段格式    ${ticker['v']}    成交量
    
    # 验证涨跌幅格式
    验证单个Ticker涨跌幅格式    ${ticker['r']}

验证单个Ticker时间戳格式
    [Arguments]    ${timestamp}
    [Documentation]    验证单个Ticker时间戳格式
    
    # 验证时间戳是整数
    Should Be True    isinstance(${timestamp}, int)    时间戳应该是整数
    
    # 验证时间戳大于0
    Should Be True    ${timestamp} > 0    时间戳应该大于0
    
    # 验证时间戳长度（13位毫秒时间戳）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${timestamp_length}=    Get Length    ${timestamp_str}
    Should Be True    ${timestamp_length} >= 10    时间戳长度应该至少10位

验证单个Ticker交易对符号格式
    [Arguments]    ${symbol}
    [Documentation]    验证单个Ticker交易对符号格式
    
    # 验证符号是字符串
    Should Be String    ${symbol}
    
    # 验证符号不为空
    Should Not Be Empty    ${symbol}
    
    # 验证符号包含下划线（期货交易对格式：base_quote）
    Should Contain    ${symbol}    _
    
    # 验证符号以_usdt结尾（期货U本位交易对）
    Should End With    ${symbol}    _usdt

验证单个Ticker价格字段格式
    [Arguments]    ${price}    ${field_name}
    [Documentation]    验证单个Ticker价格字段格式
    
    # 价格可能为字符串"0"或数字0，或者正常的价格值
    ${price_type}=    Evaluate    type(${price}).__name__
    Should Be True    '${price_type}' in ['str', 'int', 'float']    ${field_name}应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${price_type}' == 'str'    Should Be True    ${price}.replace('.', '').replace('-', '').isdigit() or ${price} == '0'    ${field_name}字符串应该是有效数字格式
    
    # 验证价格大于等于0
    ${price_float}=    Run Keyword If    '${price_type}' == 'str'    Convert To Number    ${price}    ELSE    Set Variable    ${price}
    Should Be True    ${price_float} >= 0    ${field_name}应该大于等于0

验证单个Ticker数量字段格式
    [Arguments]    ${amount}    ${field_name}
    [Documentation]    验证单个Ticker数量字段格式
    
    # 数量可能为字符串"0"或数字0，或者正常的数量值
    ${amount_type}=    Evaluate    type(${amount}).__name__
    Should Be True    '${amount_type}' in ['str', 'int', 'float']    ${field_name}应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${amount_type}' == 'str'    Should Be True    ${amount}.replace('.', '').isdigit() or ${amount} == '0'    ${field_name}字符串应该是有效数字格式
    
    # 验证数量大于等于0
    ${amount_float}=    Run Keyword If    '${amount_type}' == 'str'    Convert To Number    ${amount}    ELSE    Set Variable    ${amount}
    Should Be True    ${amount_float} >= 0    ${field_name}应该大于等于0

验证单个Ticker涨跌幅格式
    [Arguments]    ${rate}
    [Documentation]    验证单个Ticker涨跌幅格式
    
    # 涨跌幅可能为字符串或数字
    ${rate_type}=    Evaluate    type(${rate}).__name__
    Should Be True    '${rate_type}' in ['str', 'int', 'float']    涨跌幅应该是字符串或数字类型
    
    # 如果是字符串，验证可以转换为数字
    Run Keyword If    '${rate_type}' == 'str'    Should Be True    ${rate}.replace('.', '').replace('-', '').isdigit() or ${rate} == '0'    涨跌幅字符串应该是有效数字格式
    
    # 验证涨跌幅在合理范围内（-1到1之间，即-100%到100%）
    ${rate_float}=    Run Keyword If    '${rate_type}' == 'str'    Convert To Number    ${rate}    ELSE    Set Variable    ${rate}
    Should Be True    ${rate_float} >= -1 and ${rate_float} <= 1    涨跌幅应该在-1到1之间