*** Settings ***
Documentation    期货U本位指数价格接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位所有指数价格
    [Documentation]    测试获取所有期货U本位指数价格
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/index-price    headers=${headers}
    验证接口响应成功    ${response}
    验证指数价格数据不为空    ${response.json()}
    验证指数价格列表格式    ${response.json()['data']}

获取期货U本位单个指数价格
    [Documentation]    测试获取单个期货U本位指数价格
    [Tags]    future-u
    ${params}=    Create Dictionary    symbol=btc_usdt
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/index-price    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证指数价格数据不为空    ${response.json()}
    验证指数价格列表格式    ${response.json()['data']}
    验证单个指数价格符号    ${response.json()['data']}    btc_usdt

获取期货U本位符号指数价格_BTC
    [Documentation]    测试获取BTC期货U本位符号指数价格
    [Tags]    future-u
    ${params}=    Create Dictionary    symbol=btc_usdt
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-index-price    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    ${data}=    Set Variable    ${response.json()['data']}
    验证符号指数价格数据结构    ${data}
    验证符号指数价格符号    ${data['s']}    btc_usdt
    验证符号指数价格价格格式    ${data['p']}
    Should Be True    ${data['t']} > 0    时间戳应该大于0
    Should Be True    isinstance($data['t'], int)    时间戳应该是整数

获取期货U本位符号指数价格_ETH
    [Documentation]    测试获取ETH期货U本位符号指数价格
    [Tags]    future-u
    ${params}=    Create Dictionary    symbol=eth_usdt
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-index-price    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    ${data}=    Set Variable    ${response.json()['data']}
    验证符号指数价格数据结构    ${data}
    验证符号指数价格符号    ${data['s']}    eth_usdt
    验证符号指数价格价格格式    ${data['p']}
    Should Be True    ${data['t']} > 0    时间戳应该大于0
    Should Be True    isinstance($data['t'], int)    时间戳应该是整数

获取期货U本位符号指数价格_SOL
    [Documentation]    测试获取SOL期货U本位符号指数价格
    [Tags]    future-u
    ${params}=    Create Dictionary    symbol=sol_usdt
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-index-price    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    ${data}=    Set Variable    ${response.json()['data']}
    验证符号指数价格数据结构    ${data}
    验证符号指数价格符号    ${data['s']}    sol_usdt
    验证符号指数价格价格格式    ${data['p']}
    Should Be True    ${data['t']} > 0    时间戳应该大于0
    Should Be True    isinstance($data['t'], int)    时间戳应该是整数

获取期货U本位符号指数价格_无效交易对
    [Documentation]    测试获取无效交易对的符号指数价格
    [Tags]    future-u
    ${params}=    Create Dictionary    symbol=invalid_pair
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-index-price    params=&{params}    headers=${headers}
    Should Be Equal As Integers    ${response.status_code}    200    HTTP状态码应该是200
    ${response_data}=    Set Variable    ${response.json()}
    Should Be Equal As Integers    ${response_data['code']}    1    无效交易对应该返回错误码1
    Should Be Equal    ${response_data['msg']}    failure    错误消息应该是failure
    Should Be Equal    ${response_data['data']}    ${None}    错误情况下data应该为null

获取期货U本位符号指数价格_缺少参数
    [Documentation]    测试缺少symbol参数的符号指数价格请求
    [Tags]    future-u
    ${headers}=    获取统一请求头
    ${response}=    发送GET请求    /v1/future-u/market/public/q/symbol-index-price    headers=${headers}
    Should Be Equal As Integers    ${response.status_code}    200    HTTP状态码应该是200
    ${response_data}=    Set Variable    ${response.json()}
    Should Be Equal As Integers    ${response_data['code']}    1    缺少参数应该返回错误码1
    Should Be Equal    ${response_data['msg']}    failure    错误消息应该是failure
    Should Be Equal    ${response_data['data']}    ${None}    错误情况下data应该为null

*** Keywords ***
验证指数价格数据不为空
    [Arguments]    ${response_data}
    Should Not Be Empty    ${response_data['data']}    指数价格数据不应该为空
    Should Be True    isinstance($response_data['data'], list)    指数价格数据应该是列表格式

验证指数价格列表格式
    [Arguments]    ${index_price_list}
    Should Be True    isinstance($index_price_list, list)    指数价格列表应该是列表格式
    Should Not Be Empty    ${index_price_list}    指数价格列表不应该为空
    FOR    ${index_price}    IN    @{index_price_list}
        验证指数价格项格式    ${index_price}
    END

验证指数价格项格式
    [Arguments]    ${index_price}
    Should Contain    ${index_price}    s    指数价格项应该包含symbol字段
    Should Contain    ${index_price}    p    指数价格项应该包含price字段
    Should Contain    ${index_price}    t    指数价格项应该包含timestamp字段
    验证指数价格符号格式    ${index_price['s']}
    验证指数价格价格格式    ${index_price['p']}
    验证指数价格时间戳格式    ${index_price['t']}

验证指数价格符号格式
    [Arguments]    ${symbol}
    Should Not Be Empty    ${symbol}    指数价格符号不应该为空
    Should Be String    ${symbol}    指数价格符号应该是字符串
    Should Match Regexp    ${symbol}    ^[a-z0-9]+_[a-z]+$    指数价格符号格式应该正确

验证指数价格价格格式
    [Arguments]    ${price}
    Should Not Be Empty    ${price}    指数价格价格不应该为空
    Should Be String    ${price}    指数价格价格应该是字符串格式
    Should Match Regexp    ${price}    ^\\d+(\\.\\d+)?$    指数价格价格应该是有效的数字格式

验证指数价格时间戳格式
    [Arguments]    ${timestamp}
    Should Be True    isinstance($timestamp, int)    指数价格时间戳应该是整数
    Should Be True    ${timestamp} > 0    指数价格时间戳应该大于0
    
    # 验证时间戳长度（毫秒级时间戳通常是13位）
    ${timestamp_str}=    Convert To String    ${timestamp}
    ${length}=    Get Length    ${timestamp_str}
    Should Be True    ${length} >= 10    指数价格时间戳长度应该合理（至少10位）

验证单个指数价格符号
    [Arguments]    ${index_price_list}    ${expected_symbol}
    ${list_length}=    Get Length    ${index_price_list}
    Should Be Equal As Integers    ${list_length}    1    单个指数价格查询应该只返回一个结果
    Should Be Equal    ${index_price_list[0]['s']}    ${expected_symbol}    返回的指数价格符号应该匹配查询参数

验证符号指数价格数据结构
    [Arguments]    ${data}
    Should Contain    ${data}    s    符号指数价格数据应该包含symbol字段
    Should Contain    ${data}    p    符号指数价格数据应该包含price字段
    Should Contain    ${data}    t    符号指数价格数据应该包含timestamp字段

验证符号指数价格符号
    [Arguments]    ${symbol}    ${expected_symbol}
    Should Not Be Empty    ${symbol}    符号指数价格符号不应该为空
    Should Be String    ${symbol}    符号指数价格符号应该是字符串
    Should Be Equal    ${symbol}    ${expected_symbol}    返回的符号应该匹配查询参数
    Should Match Regexp    ${symbol}    ^[a-z0-9]+_[a-z]+$    符号指数价格符号格式应该正确

验证符号指数价格价格格式
    [Arguments]    ${price}
    Should Not Be Empty    ${price}    符号指数价格价格不应该为空
    Should Be String    ${price}    符号指数价格价格应该是字符串格式
    Should Match Regexp    ${price}    ^\\d+(\\.\\d+)?$    符号指数价格价格应该是有效的数字格式