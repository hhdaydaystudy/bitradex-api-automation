*** Settings ***
Documentation    市场交易对接口测试
Resource         ../../../src/bitradex_automation/keywords/common.robot
Suite Setup      测试环境初始化

*** Test Cases ***
获取市场交易对列表
    [Documentation]    验证市场交易对接口功能
    [Tags]    market
    
    # 获取统一请求头
    ${headers}=    获取统一请求头
    
    # 发送请求
    ${response}=    发送GET请求    /v1/spot/market/public/symbol    headers=${headers}
    验证接口响应成功    ${response}
    验证响应包含字段    ${response}    data
    完整输出JSON响应    ${response}
    
    # 验证响应数据结构
    ${data}=    Get From Dictionary    ${response.json()}    data
    Should Be True    isinstance($data, (list, dict))    响应数据应该是列表或字典格式
    
    # 如果是列表，验证交易对列表结构
    Run Keyword If    isinstance($data, list)    验证交易对列表结构    ${data}
    # 如果是字典，验证字典结构
    Run Keyword If    isinstance($data, dict)    验证交易对字典结构    ${data}
    
    # 记录测试简报
    本次测试简报    获取市场交易对列表    /v1/spot/market/public/symbol    ${response}

*** Keywords ***
验证交易对列表结构
    [Arguments]    ${symbol_list}
    [Documentation]    验证交易对列表的数据结构
    
    # 验证是列表类型
    Should Be True    isinstance($symbol_list, list)    交易对数据应该是列表格式
    
    # 记录列表长度
    ${length}=    Get Length    ${symbol_list}
    Log    交易对列表包含 ${length} 个交易对
    
    # 如果列表不为空，验证第一个交易对的结构
    Run Keyword If    ${length} > 0    验证交易对项结构    ${symbol_list[0]}

验证交易对字典结构
    [Arguments]    ${symbol_dict}
    [Documentation]    验证交易对字典的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($symbol_dict, dict)    交易对数据应该是字典格式
    
    # 记录字典键值对数量
    ${keys}=    Get Dictionary Keys    ${symbol_dict}
    ${count}=    Get Length    ${keys}
    Log    交易对字典包含 ${count} 个字段
    
    # 记录字典内容
    Log    交易对字典内容: ${symbol_dict}

验证交易对项结构
    [Arguments]    ${symbol_item}
    [Documentation]    验证单个交易对的数据结构
    
    # 验证是字典类型
    Should Be True    isinstance($symbol_item, dict)    交易对项应该是字典格式
    
    # 记录交易对项内容
    Log    交易对项内容: ${symbol_item}
    
    # 检查常见字段
    ${has_symbol}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    symbol
    Run Keyword If    ${has_symbol}    Log    交易对符号: ${symbol_item['symbol']}
    
    ${has_base_currency}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    baseCurrency
    Run Keyword If    ${has_base_currency}    Log    基础货币: ${symbol_item['baseCurrency']}
    
    ${has_quote_currency}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    quoteCurrency
    Run Keyword If    ${has_quote_currency}    Log    计价货币: ${symbol_item['quoteCurrency']}
    
    ${has_status}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    status
    Run Keyword If    ${has_status}    Log    交易对状态: ${symbol_item['status']}
    
    ${has_price_precision}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    pricePrecision
    Run Keyword If    ${has_price_precision}    Log    价格精度: ${symbol_item['pricePrecision']}
    
    ${has_quantity_precision}=    Run Keyword And Return Status    Dictionary Should Contain Key    ${symbol_item}    quantityPrecision
    Run Keyword If    ${has_quantity_precision}    Log    数量精度: ${symbol_item['quantityPrecision']}