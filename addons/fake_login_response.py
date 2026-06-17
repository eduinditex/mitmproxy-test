from mitmproxy import http


def response(flow: http.HTTPFlow) -> None:
    if flow.request.method != "POST":
        return

    if flow.request.path != "/api/login":
        return

    flow.response.status_code = 200
    flow.response.reason = "OK"
    flow.response.headers["Content-Type"] = "application/json"
    flow.response.text = '{"message":"todo locooooo"}'
