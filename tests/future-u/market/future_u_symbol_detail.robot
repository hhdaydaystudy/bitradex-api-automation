*** Settings ***
Documentation    期货U本位交易对详情接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取期货U本位交易对详情
    [Documentation]    验证期货U本位交易对详情接口功能
    [Tags]    future-u
    
    # 设置查询参数
    &{params}=    Create Dictionary    symbol=btc_usdt
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/future-u/market/public/symbol/detail    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Not Be Equal    ${data}    ${None}    响应数据不应该为空
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证交易对详情列表结构
    Run Keyword If    isinstance($data, list)    验证期货交易对详情列表结构    ${data}
    # 如果是字典，直接验证单个交易对详情项结构
    Run Keyword If    isinstance($data, dict)    验证期货交易对详情项结构    ${data}
    
    本次测试简报    获取期货U本位交易对详情    /v1/future-u/market/public/symbol/detail    ${response}

获取期货U本位其他交易对详情
    [Documentation]    验证期货U本位其他交易对详情接口功能
    [Tags]    future-u
    
    # 设置查询参数 - 其他交易对
    &{params}=    Create Dictionary    symbol=eth_usdt
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/future-u/market/public/symbol/detail    params=&{params}    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Not Be Equal    ${data}    ${None}    响应数据不应该为空
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证交易对详情列表结构
    Run Keyword If    isinstance($data, list)    验证期货交易对详情列表结构    ${data}
    Run Keyword If    isinstance($data, dict)    验证期货交易对详情项结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取期货U本位其他交易对详情    /v1/future-u/market/public/symbol/detail    ${response}

*** Keywords ***
验证期货交易对详情列表结构
    [Arguments]    ${symbol_detail_list}
    [Documentation]    验证期货交易对详情列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($symbol_detail_list, list)    数据应该是列表格式
    
    # 验证列表不为空
    ${list_length}=    Get Length    ${symbol_detail_list}
    Should Be True    ${list_length} > 0    交易对详情列表不应为空
    
    # 验证列表中的每个交易对详情项
    FOR    ${symbol_detail}    IN    @{symbol_detail_list}
        验证期货交易对详情项结构    ${symbol_detail}
    END

验证期货交易对详情字典结构
    [Arguments]    ${symbol_detail_dict}
    [Documentation]    验证期货交易对详情字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($symbol_detail_dict, dict)    数据应该是字典格式
    
    # 验证字典不为空
    ${dict_keys}=    Get Dictionary Keys    ${symbol_detail_dict}
    ${keys_length}=    Get Length    ${dict_keys}
    Should Be True    ${keys_length} > 0    交易对详情字典不应为空
    
    # 验证字典中的每个交易对详情项
    FOR    ${key}    IN    @{dict_keys}
        ${symbol_detail}=    Get From Dictionary    ${symbol_detail_dict}    ${key}
        验证期货交易对详情项结构    ${symbol_detail}
    END

验证期货交易对详情项结构
    [Arguments]    ${symbol_detail}
    [Documentation]    验证单个期货交易对详情项的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($symbol_detail, dict)    交易对详情项应该是字典格式
    
    # 验证必要字段存在
    Dictionary Should Contain Key    ${symbol_detail}    symbol    交易对详情应包含symbol字段
    
    # 验证symbol字段
    ${symbol}=    Get From Dictionary    ${symbol_detail}    symbol
    验证交易对符号    ${symbol}
    
    # 验证可选字段（如果存在）
    Run Keyword If    'baseAsset' in $symbol_detail    验证基础资产    ${symbol_detail['baseAsset']}
    Run Keyword If    'quoteAsset' in $symbol_detail    验证计价资产    ${symbol_detail['quoteAsset']}
    Run Keyword If    'status' in $symbol_detail    验证交易对状态    ${symbol_detail['status']}
    Run Keyword If    'baseAssetPrecision' in $symbol_detail    验证基础资产精度    ${symbol_detail['baseAssetPrecision']}
    Run Keyword If    'quotePrecision' in $symbol_detail    验证计价精度    ${symbol_detail['quotePrecision']}
    Run Keyword If    'orderTypes' in $symbol_detail    验证订单类型    ${symbol_detail['orderTypes']}
    Run Keyword If    'icebergAllowed' in $symbol_detail    验证冰山订单允许    ${symbol_detail['icebergAllowed']}
    Run Keyword If    'ocoAllowed' in $symbol_detail    验证OCO订单允许    ${symbol_detail['ocoAllowed']}
    Run Keyword If    'isSpotTradingAllowed' in $symbol_detail    验证现货交易允许    ${symbol_detail['isSpotTradingAllowed']}
    Run Keyword If    'isMarginTradingAllowed' in $symbol_detail    验证保证金交易允许    ${symbol_detail['isMarginTradingAllowed']}
    Run Keyword If    'filters' in $symbol_detail    验证过滤器    ${symbol_detail['filters']}
    Run Keyword If    'permissions' in $symbol_detail    验证权限    ${symbol_detail['permissions']}
    
    # 记录验证结果
    Log    ✅ 期货交易对详情项验证通过: ${symbol}

验证交易对符号
    [Arguments]    ${symbol}
    [Documentation]    验证交易对符号格式
    
    Should Be String    ${symbol}    交易对符号应该是字符串
    Should Not Be Empty    ${symbol}    交易对符号不应为空
    Should Match Regexp    ${symbol}    ^[A-Za-z0-9]+_[A-Za-z0-9]+$    交易对符号应符合格式要求（如btc_usdt或BTC_USDT）

验证基础资产
    [Arguments]    ${base_asset}
    [Documentation]    验证基础资产
    
    Should Be String    ${base_asset}    基础资产应该是字符串
    Should Not Be Empty    ${base_asset}    基础资产不应为空
    Should Match Regexp    ${base_asset}    ^[A-Z0-9]+$    基础资产应该是大写字母和数字

验证计价资产
    [Arguments]    ${quote_asset}
    [Documentation]    验证计价资产
    
    Should Be String    ${quote_asset}    计价资产应该是字符串
    Should Not Be Empty    ${quote_asset}    计价资产不应为空
    Should Match Regexp    ${quote_asset}    ^[A-Z0-9]+$    计价资产应该是大写字母和数字

验证交易对状态
    [Arguments]    ${status}
    [Documentation]    验证交易对状态
    
    Should Be String    ${status}    交易对状态应该是字符串
    Should Be True    $status.upper() in ['TRADING', 'PRE_TRADING', 'POST_TRADING', 'END_OF_DAY', 'HALT', 'AUCTION_MATCH', 'BREAK']    交易对状态应该是有效值

验证基础资产精度
    [Arguments]    ${precision}
    [Documentation]    验证基础资产精度
    
    Should Be True    isinstance($precision, int)    基础资产精度应该是整数
    Should Be True    ${precision} >= 0    基础资产精度应该大于等于0
    Should Be True    ${precision} <= 18    基础资产精度应该小于等于18

验证计价精度
    [Arguments]    ${precision}
    [Documentation]    验证计价精度
    
    Should Be True    isinstance($precision, int)    计价精度应该是整数
    Should Be True    ${precision} >= 0    计价精度应该大于等于0
    Should Be True    ${precision} <= 18    计价精度应该小于等于18

验证订单类型
    [Arguments]    ${order_types}
    [Documentation]    验证订单类型列表
    
    Should Be True    isinstance($order_types, list)    订单类型应该是列表
    ${length}=    Get Length    ${order_types}
    Should Be True    ${length} > 0    订单类型列表不应为空
    
    FOR    ${order_type}    IN    @{order_types}
        Should Be String    ${order_type}    订单类型应该是字符串
        Should Be True    $order_type.upper() in ['LIMIT', 'LIMIT_MAKER', 'MARKET', 'STOP_LOSS', 'STOP_LOSS_LIMIT', 'TAKE_PROFIT', 'TAKE_PROFIT_LIMIT']    订单类型应该是有效值
    END

验证冰山订单允许
    [Arguments]    ${iceberg_allowed}
    [Documentation]    验证冰山订单是否允许
    
    Should Be True    isinstance($iceberg_allowed, bool)    冰山订单允许标志应该是布尔值

验证OCO订单允许
    [Arguments]    ${oco_allowed}
    [Documentation]    验证OCO订单是否允许
    
    Should Be True    isinstance($oco_allowed, bool)    OCO订单允许标志应该是布尔值

验证现货交易允许
    [Arguments]    ${spot_trading_allowed}
    [Documentation]    验证现货交易是否允许
    
    Should Be True    isinstance($spot_trading_allowed, bool)    现货交易允许标志应该是布尔值

验证保证金交易允许
    [Arguments]    ${margin_trading_allowed}
    [Documentation]    验证保证金交易是否允许
    
    Should Be True    isinstance($margin_trading_allowed, bool)    保证金交易允许标志应该是布尔值

验证过滤器
    [Arguments]    ${filters}
    [Documentation]    验证过滤器列表
    
    Should Be True    isinstance($filters, list)    过滤器应该是列表
    
    FOR    ${filter}    IN    @{filters}
        Should Be True    isinstance($filter, dict)    过滤器项应该是字典
        Dictionary Should Contain Key    ${filter}    filterType    过滤器应包含filterType字段
    END

验证权限
    [Arguments]    ${permissions}
    [Documentation]    验证权限列表
    
    Should Be True    isinstance($permissions, list)    权限应该是列表
    
    FOR    ${permission}    IN    @{permissions}
        Should Be String    ${permission}    权限应该是字符串
        Should Be True    $permission.upper() in ['SPOT', 'MARGIN', 'LEVERAGED', 'TRD_GRP_002', 'TRD_GRP_003', 'TRD_GRP_004', 'TRD_GRP_005']    权限应该是有效值
    END