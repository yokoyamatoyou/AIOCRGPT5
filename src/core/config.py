
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    OPENAI_API_KEY: str = "YOUR_API_KEY_HERE"
    # デフォルトのOCR同時実行数。Noneの場合は制限なし。
    OCR_MAX_CONCURRENCY: int | None = None

    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"

settings = Settings()
