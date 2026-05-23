# Token 刷新机制组内分享（BitRadeX API 自动化）

## 1. 目标

本文用于组内统一说明：当接口鉴权失败时，自动化用例如何识别并刷新 Token，然后重试原请求。

## 2. 当前实现位置

- 用例触发刷新逻辑：`tests/invite/profit_analysis.robot`
- 刷新与重试关键字：`src/bitradex_automation/keywords/common.robot`

## 3. 刷新触发条件

当前用例已支持两类鉴权失败判断：

1. HTTP 状态码为 `401`
2. HTTP 200，但业务字段 `code=401`

命中任一条件即触发刷新并重试。

## 4. 刷新流程

1. 先请求业务接口（携带 `ACCESS_TOKEN`）。
2. 若鉴权失败（HTTP 401 或业务 code=401），调用刷新关键字。
3. 刷新关键字调用：
   - `POST /v1/uaa/authorize/token/refresh?refreshToken=<REFRESH_TOKEN>`
4. 若刷新返回 `status_code=200` 且 `code=0`：
   - 读取 `new_access_token`、`new_refresh_token`
   - 更新全局变量
   - 用新 `access token` 重新请求原接口
5. 若刷新失败：
   - 直接 Fail，并输出刷新接口返回内容

## 5. 关键实现细节

### 5.1 为什么要同时判断 HTTP 401 和业务 code=401

部分网关/后端会返回 HTTP 200，但把鉴权失败放在业务 code 字段里。  
只判断 HTTP 状态码会漏掉这种场景，导致“未触发刷新直接断言失败”。

### 5.2 刷新接口 URL 参数写法

`RequestsLibrary` 在 URL 中有 `=` 时，建议显式写 `url=` 参数，避免解析歧义：

```robot
${resp}=    POST On Session    api_session    url=/v1/uaa/authorize/token/refresh?refreshToken=${refresh_token}    headers=${headers}    json={}
```

## 6. 常见失败与含义

- `code=909, msg=refreshToken错误`
  - 含义：refresh token 无效（过期、已轮换、被吊销、环境不匹配）
- `401 != 0`
  - 含义：业务断言期望 `code=0`，实际鉴权失败，且未成功刷新

## 7. 环境差异说明

- `bitradex_test`：当前这条用例可跑通
- `prod`：若 token 失效会刷新失败，需要新的 prod token 对

注意：token 必须满足以下一致性：

1. `ACCESS_TOKEN` 与 `REFRESH_TOKEN` 属于同一账号会话
2. token 与运行环境一致（test token 不可直接用于 prod）
3. refresh token 未过期且未被轮换

## 8. 推荐运行命令

```bash
# 测试环境
./venv/bin/robot -v TEST_ENV:bitradex_test tests/invite/profit_analysis.robot

# 线上环境
./venv/bin/robot -v TEST_ENV:prod tests/invite/profit_analysis.robot
```