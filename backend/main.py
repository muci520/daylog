import base64
import json
import os
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import httpx

app = FastAPI(title="Daylog Food Analyzer")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

DEEPSEEK_API_KEY = os.getenv("DEEPSEEK_API_KEY", "")
DEEPSEEK_BASE_URL = os.getenv("DEEPSEEK_BASE_URL", "https://api.deepseek.com")


class FoodAnalysis(BaseModel):
    food_name: str
    calories: int
    detail: str


@app.get("/")
async def root():
    return {"status": "Daylog Food Analyzer running"}


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.post("/analyze-food", response_model=FoodAnalysis)
async def analyze_food(file: UploadFile = File(...)):
    if not DEEPSEEK_API_KEY:
        return FoodAnalysis(food_name="未配置API", calories=0, detail="请先配置 DeepSeek API Key")

    if file.content_type and not file.content_type.startswith("image/"):
        raise HTTPException(400, "请上传图片文件")

    image_bytes = await file.read()
    image_b64 = base64.b64encode(image_bytes).decode("utf-8")
    media_type = file.content_type or "image/jpeg"

    # Resize hint: DeepSeek vision works best with reasonable image sizes
    # If image is too large, it'll still work but may be slower

    prompt = """分析这张食物图片，估算热量。以JSON格式返回：
{
  "food_name": "食物名称（中文）",
  "calories": 估算热量（整数，单位kcal）,
  "detail": "简短说明（包含分量估算）"
}
只返回JSON，不要其他文字。"""

    try:
        async with httpx.AsyncClient(timeout=45) as client:
            resp = await client.post(
                f"{DEEPSEEK_BASE_URL}/chat/completions",
                headers={
                    "Authorization": f"Bearer {DEEPSEEK_API_KEY}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": "deepseek-chat",
                    "max_tokens": 256,
                    "messages": [{
                        "role": "user",
                        "content": [
                            {
                                "type": "image_url",
                                "image_url": {
                                    "url": f"data:{media_type};base64,{image_b64}"
                                },
                            },
                            {"type": "text", "text": prompt},
                        ],
                    }],
                },
            )

        if resp.status_code != 200:
            return FoodAnalysis(food_name="分析失败", calories=0, detail=f"API错误({resp.status_code}): {resp.text[:80]}")

        result = resp.json()
        text = result["choices"][0]["message"]["content"].strip()

        # Remove markdown code fences if present
        if text.startswith("```"):
            lines = text.split("\n")
            if lines[0].startswith("```"):
                lines = lines[1:]
            if lines and lines[-1].strip() == "```":
                lines = lines[:-1]
            text = "\n".join(lines).strip()

        data = json.loads(text)
        return FoodAnalysis(
            food_name=data.get("food_name", "未知食物"),
            calories=int(data.get("calories") or 0),
            detail=data.get("detail", ""),
        )

    except json.JSONDecodeError:
        return FoodAnalysis(food_name="解析失败", calories=0, detail=f"AI返回: {text[:80] if text else '空'}")
    except Exception as e:
        return FoodAnalysis(food_name="分析出错", calories=0, detail=str(e)[:100])


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
