*** Settings ***
Documentation    余额货币列表接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取余额货币列表
    [Documentation]    验证余额货币列表接口功能
    [Tags]    spot
    
    # 设置查询参数
    &{params}=    Create Dictionary    version=4a2bb64c7fc890df605105b750aac8b3
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    GET On Session    api_session    url=/v1/spot/balance/public/currencies    params=&{params}    headers=${headers}    expected_status=any
    Should Be Equal As Integers    ${response.status_code}    200
    ${resp_json}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${resp_json}    data
    ${json_str}=    Evaluate    json.dumps($resp_json, ensure_ascii=False, indent=2)    json
    Log    ${json_str}    console=yes
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证货币列表结构
    Run Keyword If    isinstance($data, list)    验证货币列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证货币字典结构    ${data}
    
    # 记录测试简报
    Log    获取余额货币列表 /v1/spot/balance/public/currencies status=${response.status_code}

*** Keywords ***
验证货币列表结构
    [Arguments]    ${currency_list}
    [Documentation]    验证货币列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($currency_list, list)    货币数据应该是列表格式
    
    ${list_length}=    Get Length    ${currency_list}
    Log    货币列表包含 ${list_length} 种货币
    
    # 如果列表不为空，验证第一个货币的结构
    Run Keyword If    ${list_length} > 0    验证货币项结构    ${currency_list[0]}

验证货币字典结构
    [Arguments]    ${currency_dict}
    [Documentation]    验证货币字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($currency_dict, dict)    货币数据应该是字典格式
    
    # 验证字典包含必要字段
    ${dict_keys}=    Get Dictionary Keys    ${currency_dict}
    Log    货币字典包含字段: ${dict_keys}
    
    # 检查常见的货币字段
    ${has_currencies}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_dict}    currencies
    ${has_symbols}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_dict}    symbols
    ${has_version}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_dict}    version
    ${has_timestamp}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_dict}    timestamp
    ${has_count}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_dict}    count
    
    Log    货币数据包含货币列表(currencies): ${has_currencies}
    Log    货币数据包含交易对(symbols): ${has_symbols}
    Log    货币数据包含版本(version): ${has_version}
    Log    货币数据包含时间戳(timestamp): ${has_timestamp}
    Log    货币数据包含数量(count): ${has_count}
    
    # 如果包含货币列表，验证货币列表结构
    Run Keyword If    ${has_currencies}    验证货币列表结构    ${currency_dict['currencies']}

验证货币项结构
    [Arguments]    ${currency_item}
    [Documentation]    验证单个货币的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($currency_item, dict)    货币项应该是字典格式
    
    # 记录货币项内容
    Log    货币项内容: ${currency_item}
    
    # 检查常见的货币字段
    ${has_currency}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    currency
    ${has_displayName}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    displayName
    ${has_fullName}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    fullName
    ${has_precision}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    maxPrecision
    ${has_confirms}=    Set Variable    ${False}
    ${has_contractAddress}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    contractAddress
    ${has_withdrawFee}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    withdrawFee
    ${has_depositStatus}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    depositStatus
    ${has_withdrawStatus}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    withdrawStatus
    ${has_networkList}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    networkList
    ${has_isMarginTradingAllowed}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    isMarginTradingAllowed
    ${has_isDebitEnabled}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    isDebitEnabled
    ${has_debitEnabled}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    debitEnabled
    ${has_ipoPurchasingAllowed}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    ipoPurchasingAllowed
    ${has_ipoSellingAllowed}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    ipoSellingAllowed
    ${has_isLegalMoney}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    isLegalMoney
    ${has_trading}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${currency_item}    trading
    
    Log    货币包含币种标识(currency): ${has_currency}
    Log    货币包含展示名称(displayName): ${has_displayName}
    Log    货币包含全名(fullName): ${has_fullName}
    Log    货币包含精度(precision): ${has_precision}
    Log    货币包含确认数(confirms): ${has_confirms}
    Log    货币包含合约地址(contractAddress): ${has_contractAddress}
    Log    货币包含提现费用(withdrawFee): ${has_withdrawFee}
    Log    货币包含充值状态(depositStatus): ${has_depositStatus}
    Log    货币包含提现状态(withdrawStatus): ${has_withdrawStatus}
    Log    货币包含网络列表(networkList): ${has_networkList}
    Log    货币包含保证金交易允许(isMarginTradingAllowed): ${has_isMarginTradingAllowed}
    Log    货币包含借贷启用(isDebitEnabled): ${has_isDebitEnabled}
    Log    货币包含借贷启用(debitEnabled): ${has_debitEnabled}
    Log    货币包含IPO购买允许(ipoPurchasingAllowed): ${has_ipoPurchasingAllowed}
    Log    货币包含IPO销售允许(ipoSellingAllowed): ${has_ipoSellingAllowed}
    Log    货币包含法币标记(isLegalMoney): ${has_isLegalMoney}
    Log    货币包含交易状态(trading): ${has_trading}
    
    # 验证具体字段值
    Run Keyword If    ${has_currency}    验证货币符号    ${currency_item['currency']}
    Run Keyword If    ${has_displayName}    验证货币名称    ${currency_item['displayName']}
    Run Keyword If    ${has_precision}    验证货币精度    ${currency_item['maxPrecision']}
    Run Keyword If    ${has_depositStatus}    验证充值状态    ${currency_item['depositStatus']}
    Run Keyword If    ${has_withdrawStatus}    验证提现状态    ${currency_item['withdrawStatus']}
    Run Keyword If    ${has_networkList}    验证网络列表    ${currency_item['networkList']}

验证货币符号
    [Arguments]    ${symbol}
    [Documentation]    验证货币符号格式
    
    # 货币符号应该是字符串
    Should Be True    isinstance($symbol, str)    货币符号应该是字符串格式
    Should Not Be Empty    ${symbol}    货币符号不应该为空
    Log    货币符号: ${symbol}

验证货币名称
    [Arguments]    ${name}
    [Documentation]    验证货币名称格式
    
    # 货币名称应该是字符串
    Should Be True    isinstance($name, str)    货币名称应该是字符串格式
    Should Not Be Empty    ${name}    货币名称不应该为空
    Log    货币名称: ${name}

验证货币精度
    [Arguments]    ${precision}
    [Documentation]    验证货币精度格式
    
    # 精度应该是数字格式
    Should Be True    isinstance($precision, (int, float))    货币精度应该是数字格式
    Should Be True    ${precision} >= 0    精度应该是非负数
    Log    货币精度: ${precision}

验证充值状态
    [Arguments]    ${deposit_status}
    [Documentation]    验证充值状态值
    
    # 当前接口返回可能是字符串/布尔值/整数状态位
    Should Be True    isinstance($deposit_status, (str, bool, int))    充值状态应该是字符串、布尔值或整数格式
    Log    充值状态: ${deposit_status}
    
    # 如果是字符串，验证状态值
    Run Keyword If    isinstance($deposit_status, str)    Should Be True    $deposit_status.upper() in ['ENABLED', 'DISABLED', 'ACTIVE', 'INACTIVE', 'TRUE', 'FALSE']    充值状态应该是有效值
    # 如果是整数，通常使用0/1状态位
    Run Keyword If    isinstance($deposit_status, int)    Should Be True    $deposit_status in [0, 1]    充值状态整数值应为0或1

验证提现状态
    [Arguments]    ${withdraw_status}
    [Documentation]    验证提现状态值
    
    # 当前接口返回可能是字符串/布尔值/整数状态位
    Should Be True    isinstance($withdraw_status, (str, bool, int))    提现状态应该是字符串、布尔值或整数格式
    Log    提现状态: ${withdraw_status}
    
    # 如果是字符串，验证状态值
    Run Keyword If    isinstance($withdraw_status, str)    Should Be True    $withdraw_status.upper() in ['ENABLED', 'DISABLED', 'ACTIVE', 'INACTIVE', 'TRUE', 'FALSE']    提现状态应该是有效值
    # 如果是整数，通常使用0/1状态位
    Run Keyword If    isinstance($withdraw_status, int)    Should Be True    $withdraw_status in [0, 1]    提现状态整数值应为0或1

验证网络列表
    [Arguments]    ${network_list}
    [Documentation]    验证网络列表结构
    
    # 网络列表应该是列表格式
    Should Be True    isinstance($network_list, list)    网络列表应该是列表格式
    
    ${list_length}=    Get Length    ${network_list}
    Log    网络列表包含 ${list_length} 个网络
    
    # 如果列表不为空，验证第一个网络的结构
    Run Keyword If    ${list_length} > 0    验证网络项结构    ${network_list[0]}

验证网络项结构
    [Arguments]    ${network_item}
    [Documentation]    验证单个网络的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($network_item, dict)    网络项应该是字典格式
    
    # 记录网络项内容
    Log    网络项内容: ${network_item}
    
    # 检查常见的网络字段
    ${has_network}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    network
    ${has_coin}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    coin
    ${has_withdrawIntegerMultiple}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawIntegerMultiple
    ${has_isDefault}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    isDefault
    ${has_depositEnable}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    depositEnable
    ${has_withdrawEnable}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawEnable
    ${has_depositDesc}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    depositDesc
    ${has_withdrawDesc}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawDesc
    ${has_specialTips}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    specialTips
    ${has_specialWithdrawTips}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    specialWithdrawTips
    ${has_name}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    name
    ${has_resetAddressStatus}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    resetAddressStatus
    ${has_addressRegex}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    addressRegex
    ${has_memoRegex}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    memoRegex
    ${has_withdrawFee}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawFee
    ${has_withdrawMin}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawMin
    ${has_withdrawMax}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    withdrawMax
    ${has_minConfirm}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    minConfirm
    ${has_unLockConfirm}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    unLockConfirm
    ${has_sameAddress}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    sameAddress
    ${has_estimatedArrivalTime}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    estimatedArrivalTime
    ${has_busy}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    busy
    ${has_contractAddress}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${network_item}    contractAddress
    
    Log    网络包含网络名(network): ${has_network}
    Log    网络包含币种(coin): ${has_coin}
    Log    网络包含提现整数倍数(withdrawIntegerMultiple): ${has_withdrawIntegerMultiple}
    Log    网络包含默认标记(isDefault): ${has_isDefault}
    Log    网络包含充值启用(depositEnable): ${has_depositEnable}
    Log    网络包含提现启用(withdrawEnable): ${has_withdrawEnable}
    Log    网络包含充值描述(depositDesc): ${has_depositDesc}
    Log    网络包含提现描述(withdrawDesc): ${has_withdrawDesc}
    Log    网络包含特殊提示(specialTips): ${has_specialTips}
    Log    网络包含特殊提现提示(specialWithdrawTips): ${has_specialWithdrawTips}
    Log    网络包含名称(name): ${has_name}
    Log    网络包含重置地址状态(resetAddressStatus): ${has_resetAddressStatus}
    Log    网络包含地址正则(addressRegex): ${has_addressRegex}
    Log    网络包含备注正则(memoRegex): ${has_memoRegex}
    Log    网络包含提现费用(withdrawFee): ${has_withdrawFee}
    Log    网络包含最小提现(withdrawMin): ${has_withdrawMin}
    Log    网络包含最大提现(withdrawMax): ${has_withdrawMax}
    Log    网络包含最小确认(minConfirm): ${has_minConfirm}
    Log    网络包含解锁确认(unLockConfirm): ${has_unLockConfirm}
    Log    网络包含相同地址(sameAddress): ${has_sameAddress}
    Log    网络包含预计到达时间(estimatedArrivalTime): ${has_estimatedArrivalTime}
    Log    网络包含繁忙状态(busy): ${has_busy}
    Log    网络包含合约地址(contractAddress): ${has_contractAddress}
