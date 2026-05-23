#!/usr/bin/env python3
"""
将 Robot Framework output.xml 转换为中文可读性更高的简版 HTML 报告。
"""

from __future__ import annotations

import argparse
import datetime as dt
import html
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="生成中文测试报告")
    parser.add_argument("--output-xml", required=True, help="Robot 输出的 output.xml 路径")
    parser.add_argument("--output-html", required=True, help="生成的中文报告 HTML 路径")
    parser.add_argument("--title", default="BitRadeX 自动化测试中文报告", help="报告标题")
    return parser.parse_args()


def fmt_duration_ms(ms: int) -> str:
    seconds = ms / 1000
    if seconds < 60:
        return f"{seconds:.2f} 秒"
    mins = int(seconds // 60)
    remain = seconds - mins * 60
    return f"{mins} 分 {remain:.2f} 秒"


def status_class(status: str) -> str:
    status = (status or "").upper()
    if status == "PASS":
        return "ok"
    if status == "FAIL":
        return "bad"
    return "unknown"


def get_elapsed_ms(status_elem: ET.Element | None) -> int:
    if status_elem is None:
        return 0
    # Robot 版本不同字段可能不同
    raw_elapsedtime = status_elem.attrib.get("elapsedtime")
    if raw_elapsedtime:
        try:
            # 旧格式通常是毫秒整数
            return int(float(raw_elapsedtime))
        except ValueError:
            pass

    raw_elapsed = status_elem.attrib.get("elapsed")
    if raw_elapsed:
        try:
            # 新格式通常是秒（可带小数），转换为毫秒
            return int(float(raw_elapsed) * 1000)
        except ValueError:
            pass

    # 兼容兜底：遍历常见字段
    for key in ("elapsedtime", "elapsed"):
        raw = status_elem.attrib.get(key)
        if not raw:
            continue
        try:
            value = float(raw)
            if key == "elapsed":
                return int(value * 1000)
            return int(value)
        except ValueError:
            continue
    return 0


def safe_text(value: str | None) -> str:
    return html.escape(value or "")


def redact_sensitive(text: str) -> str:
    if not text:
        return text
    masked = text
    masked = re.sub(r"(Bearer\s+)([A-Za-z0-9\-_.]+)", r"\1***", masked, flags=re.IGNORECASE)
    masked = re.sub(r"(refreshToken=)([^ \n]+)", r"\1***", masked, flags=re.IGNORECASE)
    masked = re.sub(r"('token':\s*')([^']+)(')", r"\1***\3", masked, flags=re.IGNORECASE)
    masked = re.sub(r"('authorization':\s*'Bearer\s+)([^']+)(')", r"\1***\3", masked, flags=re.IGNORECASE)
    return masked


def extract_between(text: str, start_pat: str, end_pat: str) -> str:
    m = re.search(start_pat + r"(.*?)" + end_pat, text, flags=re.DOTALL)
    if not m:
        return ""
    return m.group(1).strip()


def maybe_pretty_json(text: str) -> str:
    if not text:
        return ""
    candidate = text.strip()
    if candidate.startswith("b'") and candidate.endswith("'"):
        candidate = candidate[2:-1]
    elif candidate.startswith('b"') and candidate.endswith('"'):
        candidate = candidate[2:-1]
    try:
        data = json.loads(candidate)
        return json.dumps(data, ensure_ascii=False, indent=2)
    except Exception:
        return text


def pretty_payload(text: str) -> str:
    if not text:
        return ""
    t = text.strip()
    if t in {"-", "None"}:
        return t
    if t in {"params=${params}", "params=&{params}", "json=${json_data}", "data=${data}"}:
        return "-"
    if t.startswith("params=") or t.startswith("json=") or t.startswith("data="):
        parts = [p.strip() for p in t.split(";") if p.strip()]
        json_part = ""
        other_parts: list[str] = []
        for p in parts:
            if p.startswith("json="):
                json_part = p.split("=", 1)[1].strip()
            else:
                other_parts.append(p)
        if json_part:
            pretty = maybe_pretty_json(json_part)
            if other_parts:
                return "\n".join(other_parts + [pretty])
            return pretty
        return "\n".join(other_parts) if other_parts else t
    return maybe_pretty_json(t)


def extract_status_code(text: str) -> str:
    if not text:
        return ""
    for pat in (r"接口响应成功，状态码:\s*([0-9]+)", r"响应状态码:\s*([0-9]+)"):
        m = re.search(pat, text)
        if m:
            return m.group(1).strip()
    return ""


def extract_response_body(text: str) -> str:
    candidate = extract_json_candidate(text)
    if candidate:
        return candidate
    m = re.search(r"响应体:\s*(.+)$", text, flags=re.DOTALL)
    if m:
        return m.group(1).strip()
    return ""


def parse_request_msg(msg: str) -> dict:
    info: dict[str, str] = {"url": "", "path_url": "", "headers": "", "body": ""}
    if not msg:
        return info
    url_m = re.search(r"(?:\w+\s+)?Request\s*:\s*url=([^\s]+)", msg)
    path_m = re.search(r"path_url=([^\s]+)", msg)
    info["url"] = url_m.group(1).strip() if url_m else ""
    info["path_url"] = path_m.group(1).strip() if path_m else ""
    info["headers"] = extract_between(msg, r"headers=", r"\n\s*body=")
    body_m = re.search(r"\n\s*body=(.+)$", msg, flags=re.DOTALL)
    info["body"] = body_m.group(1).strip() if body_m else ""
    return {k: redact_sensitive(v) for k, v in info.items()}


def parse_response_msg(msg: str) -> dict:
    info: dict[str, str] = {"url": "", "status": "", "reason": "", "headers": "", "body": ""}
    if not msg:
        return info
    url_m = re.search(r"(?:\w+\s+)?Response\s*:\s*url=([^\s]+)", msg)
    status_m = re.search(r"status=([0-9]+)", msg)
    reason_m = re.search(r"reason=([^\n]+)", msg)
    info["url"] = url_m.group(1).strip() if url_m else ""
    info["status"] = status_m.group(1).strip() if status_m else ""
    info["reason"] = reason_m.group(1).strip() if reason_m else ""
    info["headers"] = extract_between(msg, r"headers=", r"\n\s*body=")
    body_m = re.search(r"\n\s*body=(.+)$", msg, flags=re.DOTALL)
    info["body"] = body_m.group(1).strip() if body_m else ""
    return {k: redact_sensitive(v) for k, v in info.items()}


def parse_request_fallback(method: str, args: list[str]) -> dict:
    info: dict[str, str] = {"url": "", "path_url": "", "body": ""}
    if not args:
        return info

    endpoint = ""
    if len(args) >= 2:
        endpoint = args[1].strip()
    for a in args[1:]:
        if a.startswith("url="):
            endpoint = a.split("=", 1)[1].strip()
            break

    body_parts = []
    for a in args:
        if a.startswith("params=") or a.startswith("json=") or a.startswith("data="):
            body_parts.append(a)

    info["path_url"] = endpoint
    info["url"] = endpoint
    info["body"] = "; ".join(body_parts)
    return {k: redact_sensitive(v) for k, v in info.items()}


def extract_json_candidate(text: str) -> str:
    if not text:
        return ""
    t = text.strip()
    if "响应体:" in t:
        t = t.split("响应体:", 1)[1].strip()
    if t.startswith("{") and t.endswith("}"):
        return t
    if t.startswith("[") and t.endswith("]"):
        return t
    l = t.find("{")
    r = t.rfind("}")
    if l != -1 and r != -1 and r > l:
        return t[l : r + 1].strip()
    l = t.find("[")
    r = t.rfind("]")
    if l != -1 and r != -1 and r > l:
        return t[l : r + 1].strip()
    return ""


def extract_test_details(test_elem: ET.Element) -> tuple[list[dict], list[dict]]:
    api_calls: list[dict] = []
    assertions: list[dict] = []
    last_api_idx: int | None = None
    msg_blocks: list[str] = []
    for m in test_elem.iter("msg"):
        t = (m.text or "").strip()
        if t:
            msg_blocks.append(t)
    msg_cursor = 0

    def consume_req_resp_msgs(method: str) -> tuple[str, str]:
        nonlocal msg_cursor
        req = ""
        resp = ""
        req_pat = re.compile(rf"(?:{re.escape(method)}\s+)?Request\s*:\s*url=", re.IGNORECASE)
        resp_pat = re.compile(rf"(?:{re.escape(method)}\s+)?Response\s*:\s*url=", re.IGNORECASE)
        i = msg_cursor
        while i < len(msg_blocks):
            if req_pat.search(msg_blocks[i]):
                req = msg_blocks[i]
                i += 1
                break
            i += 1
        while i < len(msg_blocks):
            if resp_pat.search(msg_blocks[i]):
                resp = msg_blocks[i]
                i += 1
                break
            i += 1
        if req or resp:
            msg_cursor = i
        return req, resp

    def walk_kw(kw: ET.Element, ctx: dict[str, str]) -> None:
        nonlocal last_api_idx

        name = kw.attrib.get("name", "")
        owner = kw.attrib.get("owner", "")
        status_elem = kw.find("status")
        kw_status = status_elem.attrib.get("status", "UNKNOWN").upper() if status_elem is not None else "UNKNOWN"
        kw_message = (status_elem.text or "").strip() if status_elem is not None else ""

        next_ctx = ctx
        if name in {"发送GET请求", "发送POST请求", "发送PUT请求", "发送DELETE请求"}:
            args = [a.text or "" for a in kw.findall("arg")]
            endpoint = args[0].strip() if args else ""
            body_parts = [a for a in args[1:] if a.startswith("params=") or a.startswith("json=") or a.startswith("data=")]
            next_ctx = {
                **ctx,
                "endpoint": endpoint,
                "body": "; ".join(body_parts),
            }

        if owner == "RequestsLibrary" and name in {"GET On Session", "POST On Session", "PUT On Session", "DELETE On Session"}:
            method = name.split()[0].upper()
            msgs = [m.text or "" for m in kw.findall("msg")]
            req_msg = next((m for m in msgs if "Request : url=" in m or "Request:" in m), "")
            resp_msg = next((m for m in msgs if "Response : url=" in m or "Response:" in m), "")
            if not req_msg and not resp_msg:
                req_msg, resp_msg = consume_req_resp_msgs(method)

            req_info = parse_request_msg(req_msg)
            resp_info = parse_response_msg(resp_msg)
            args = [a.text or "" for a in kw.findall("arg")]
            fallback_info = parse_request_fallback(method, args)
            if (fallback_info.get("url", "").startswith("${") or fallback_info.get("path_url", "").startswith("${")) and next_ctx.get("endpoint"):
                fallback_info["url"] = next_ctx["endpoint"]
                fallback_info["path_url"] = next_ctx["endpoint"]
            if not fallback_info.get("body") and next_ctx.get("body"):
                fallback_info["body"] = next_ctx["body"]

            if not (req_info.get("url") or req_info.get("path_url") or req_info.get("body")):
                req_info = {**req_info, **fallback_info}
            elif not req_info.get("body"):
                req_info["body"] = fallback_info.get("body", "")

            api_calls.append(
                {
                    "method": method,
                    "status": kw_status,
                    "url": req_info.get("url") or resp_info.get("url"),
                    "path_url": req_info.get("path_url", ""),
                    "args": redact_sensitive(", ".join(args)),
                    "req_headers": req_info.get("headers", ""),
                    "req_body": req_info.get("body", ""),
                    "resp_status": resp_info.get("status", ""),
                    "resp_reason": resp_info.get("reason", ""),
                    "resp_body": resp_info.get("body", ""),
                }
            )
            last_api_idx = len(api_calls) - 1
        elif name in {"完整输出JSON响应", "打印响应内容"}:
            if last_api_idx is not None and not api_calls[last_api_idx].get("resp_body"):
                msgs = [m.text or "" for m in kw.iter("msg")]
                text = "\n".join([m for m in msgs if m]).strip()
                body = extract_response_body(text)
                if body:
                    api_calls[last_api_idx]["resp_body"] = redact_sensitive(body)

            if last_api_idx is not None and not api_calls[last_api_idx].get("resp_status"):
                msgs = [m.text or "" for m in kw.iter("msg")]
                text = "\n".join([m for m in msgs if m]).strip()
                status_code = extract_status_code(text)
                if status_code:
                    api_calls[last_api_idx]["resp_status"] = status_code

        if name in {"验证接口响应成功", "验证接口响应状态码"}:
            if last_api_idx is not None and not api_calls[last_api_idx].get("resp_status"):
                msgs = [m.text or "" for m in kw.iter("msg")]
                text = "\n".join([m for m in msgs if m]).strip()
                status_code = extract_status_code(text)
                if status_code:
                    api_calls[last_api_idx]["resp_status"] = status_code

        is_assert = (
            (owner == "BuiltIn" and name.startswith("Should Be Equal"))
            or name in {"验证响应字段值", "验证接口响应成功", "验证接口响应状态码", "验证响应JSON字段"}
        )
        if is_assert:
            args = [a.text or "" for a in kw.findall("arg")]
            assertions.append(
                {
                    "name": name,
                    "owner": owner or "-",
                    "status": kw_status,
                    "args": redact_sensitive(", ".join(args)) or "-",
                    "message": redact_sensitive(kw_message) or "-",
                }
            )

        for child in kw.findall("kw"):
            walk_kw(child, next_ctx)

    for kw in test_elem.findall("kw"):
        walk_kw(kw, {})

    return api_calls, assertions


def parse_output(xml_path: Path) -> dict:
    tree = ET.parse(xml_path)
    root = tree.getroot()

    tests = []
    for test_elem in root.findall(".//test"):
        name = test_elem.attrib.get("name", "")
        longname = test_elem.attrib.get("longname", name)
        status_elem = test_elem.find("status")
        status = (status_elem.attrib.get("status", "UNKNOWN") if status_elem is not None else "UNKNOWN").upper()
        message = (status_elem.text or "").strip() if status_elem is not None else ""
        elapsed_ms = get_elapsed_ms(status_elem)
        doc_text = (test_elem.findtext("doc") or "").strip()
        tags = [t.text.strip() for t in test_elem.findall("./tags/tag") if t.text]
        api_calls, assertions = extract_test_details(test_elem)

        tests.append(
            {
                "name": name,
                "longname": longname,
                "status": status,
                "message": message,
                "elapsed_ms": elapsed_ms,
                "doc": doc_text,
                "tags": tags,
                "api_calls": api_calls,
                "assertions": assertions,
            }
        )

    total = len(tests)
    passed = sum(1 for t in tests if t["status"] == "PASS")
    failed = sum(1 for t in tests if t["status"] == "FAIL")
    skipped = max(0, total - passed - failed)
    pass_rate = (passed / total * 100) if total else 0.0
    total_elapsed_ms = sum(int(t["elapsed_ms"]) for t in tests)

    failed_tests = [t for t in tests if t["status"] == "FAIL"]

    generated = root.attrib.get("generated", "")
    return {
        "generated": generated,
        "tests": tests,
        "failed_tests": failed_tests,
        "summary": {
            "total": total,
            "passed": passed,
            "failed": failed,
            "skipped": skipped,
            "pass_rate": pass_rate,
            "total_elapsed_ms": total_elapsed_ms,
        },
    }


def build_html(title: str, report: dict) -> str:
    summary = report["summary"]
    now = dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    failed_rows = []
    for t in report["failed_tests"]:
        failed_rows.append(
            f"""
            <tr>
              <td>{safe_text(t['longname'])}</td>
              <td>{fmt_duration_ms(int(t['elapsed_ms']))}</td>
              <td><pre>{safe_text(t['message'])}</pre></td>
            </tr>
            """
        )
    failed_table = "".join(failed_rows) or '<tr><td colspan="3">无失败用例</td></tr>'

    detail_blocks = []
    for idx, t in enumerate(report["tests"], start=1):
        tags = ", ".join(t["tags"]) if t["tags"] else "-"
        api_rows = []
        for call in t["api_calls"]:
            api_rows.append(
                f"""
                <tr>
                  <td>{safe_text(call['method'])}</td>
                  <td>{safe_text(call['url'] or '-')}</td>
                  <td>{safe_text(call['resp_status'] or '-')}</td>
                  <td><pre class="payload">{safe_text(pretty_payload(call['req_body'] or '-'))}</pre></td>
                  <td><pre class="payload">{safe_text(pretty_payload(call['resp_body'] or '-'))}</pre></td>
                </tr>
                """
            )
        api_table = "".join(api_rows) or '<tr><td colspan="5">未捕获到接口调用</td></tr>'

        assertion_rows = []
        for a in t["assertions"]:
            assertion_rows.append(
                f"""
                <tr>
                  <td>{safe_text(a['name'])}</td>
                  <td><span class="pill {status_class(a['status'])}">{safe_text(a['status'])}</span></td>
                  <td><pre>{safe_text(a['args'])}</pre></td>
                  <td><pre>{safe_text(a['message'])}</pre></td>
                </tr>
                """
            )
        assertion_table = "".join(assertion_rows) or '<tr><td colspan="4">未捕获到断言关键字</td></tr>'

        detail_blocks.append(
            f"""
            <details class="case">
              <summary>
                {idx}. {safe_text(t['longname'])}
                <span class="pill {status_class(t['status'])}">{safe_text(t['status'])}</span>
                <span class="meta-inline">耗时：{fmt_duration_ms(int(t['elapsed_ms']))} | 标签：{safe_text(tags)}</span>
              </summary>
              <div class="case-body">
                <table>
                  <thead>
                    <tr><th>用例说明</th><th>状态</th><th>耗时</th><th>标签</th></tr>
                  </thead>
                  <tbody>
                    <tr>
                      <td>{safe_text(t['doc'] or '-')}</td>
                      <td><span class="pill {status_class(t['status'])}">{safe_text(t['status'])}</span></td>
                      <td>{fmt_duration_ms(int(t['elapsed_ms']))}</td>
                      <td>{safe_text(tags)}</td>
                    </tr>
                  </tbody>
                </table>
                <h3>接口调用</h3>
                <table>
                  <thead>
                    <tr><th>方法</th><th>请求地址</th><th>HTTP状态</th><th>请求参数/Body</th><th>返回结果/Body</th></tr>
                  </thead>
                  <tbody>{api_table}</tbody>
                </table>
                <h3>断言结果</h3>
                <table>
                  <thead>
                    <tr><th>断言关键字</th><th>结果</th><th>断言入参</th><th>失败信息</th></tr>
                  </thead>
                  <tbody>{assertion_table}</tbody>
                </table>
              </div>
            </details>
            """
        )
    detail_html = "".join(detail_blocks) or "<p>无用例明细。</p>"

    return f"""<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>{safe_text(title)}</title>
  <style>
    body {{
      font-family: -apple-system, BlinkMacSystemFont, "PingFang SC", "Microsoft YaHei", sans-serif;
      margin: 24px;
      color: #1f2937;
      background: #f8fafc;
    }}
    h1, h2 {{ margin: 0 0 12px; }}
    h3 {{ margin: 8px 0; font-size: 15px; }}
    .meta {{ color: #6b7280; margin-bottom: 16px; }}
    .cards {{
      display: grid;
      grid-template-columns: repeat(5, minmax(120px, 1fr));
      gap: 12px;
      margin-bottom: 20px;
    }}
    .card {{
      background: #fff;
      border: 1px solid #e5e7eb;
      border-radius: 10px;
      padding: 12px 14px;
    }}
    .card .k {{ color: #6b7280; font-size: 12px; }}
    .card .v {{ font-size: 24px; font-weight: 700; margin-top: 6px; }}
    .ok-text {{ color: #0f766e; }}
    .bad-text {{ color: #b91c1c; }}
    table {{
      width: 100%;
      border-collapse: collapse;
      background: #fff;
      border: 1px solid #e5e7eb;
      border-radius: 10px;
      overflow: hidden;
      margin-bottom: 20px;
    }}
    th, td {{
      border-bottom: 1px solid #eef2f7;
      text-align: left;
      padding: 10px 12px;
      vertical-align: top;
      font-size: 14px;
    }}
    th {{
      background: #f3f4f6;
      color: #374151;
      font-weight: 600;
    }}
    .pill {{
      display: inline-block;
      font-size: 12px;
      padding: 2px 8px;
      border-radius: 999px;
      font-weight: 600;
    }}
    .pill.ok {{ background: #dcfce7; color: #166534; }}
    .pill.bad {{ background: #fee2e2; color: #991b1b; }}
    .pill.unknown {{ background: #e5e7eb; color: #374151; }}
    pre {{
      margin: 0;
      white-space: pre-wrap;
      word-break: break-word;
      font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
      font-size: 12px;
      color: #374151;
    }}
    pre.payload {{
      white-space: pre-wrap;
      word-break: break-word;
      overflow: auto;
      max-height: 360px;
      padding: 10px 12px;
      background: #f9fafb;
      color: #111827;
      border-radius: 8px;
      border: 1px solid #e5e7eb;
    }}
    .case {{
      background: #fff;
      border: 1px solid #e5e7eb;
      border-radius: 10px;
      margin-bottom: 12px;
      padding: 8px 10px;
    }}
    .case summary {{
      cursor: pointer;
      font-weight: 600;
      color: #111827;
      outline: none;
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
      align-items: center;
    }}
    .meta-inline {{
      color: #6b7280;
      font-size: 12px;
      font-weight: 500;
    }}
    .case-body {{
      margin-top: 10px;
    }}
  </style>
</head>
<body>
  <h1>{safe_text(title)}</h1>
  <div class="meta">生成时间：{safe_text(now)} | Robot生成时间：{safe_text(report['generated'] or '-')}</div>

  <div class="cards">
    <div class="card"><div class="k">用例总数</div><div class="v">{summary['total']}</div></div>
    <div class="card"><div class="k">通过</div><div class="v ok-text">{summary['passed']}</div></div>
    <div class="card"><div class="k">失败</div><div class="v bad-text">{summary['failed']}</div></div>
    <div class="card"><div class="k">跳过/其他</div><div class="v">{summary['skipped']}</div></div>
    <div class="card"><div class="k">通过率</div><div class="v">{summary['pass_rate']:.2f}%</div></div>
  </div>

  <div class="cards" style="grid-template-columns: repeat(1, minmax(200px, 1fr));">
    <div class="card"><div class="k">总耗时</div><div class="v">{fmt_duration_ms(int(summary['total_elapsed_ms']))}</div></div>
  </div>

  <h2>失败用例（重点关注）</h2>
  <table>
    <thead>
      <tr><th>用例</th><th>耗时</th><th>失败原因</th></tr>
    </thead>
    <tbody>
      {failed_table}
    </tbody>
  </table>

  <h2>用例明细（点击展开）</h2>
  {detail_html}
</body>
</html>
"""


def main() -> int:
    args = parse_args()
    xml_path = Path(args.output_xml)
    html_path = Path(args.output_html)

    if not xml_path.exists():
        raise SystemExit(f"未找到 output.xml: {xml_path}")

    report = parse_output(xml_path)
    html_content = build_html(args.title, report)
    html_path.parent.mkdir(parents=True, exist_ok=True)
    html_path.write_text(html_content, encoding="utf-8")
    print(f"中文报告已生成: {html_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
