from fastapi import FastAPI

app = FastAPI(title="数字员工管理系统")


@app.get("/api/health")
def health() -> dict[str, str]:
    """供前端检查本地 API 是否正常响应。"""
    return {"status": "ok"}
