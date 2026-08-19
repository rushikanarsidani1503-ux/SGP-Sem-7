import datetime

from pydantic import BaseModel, ConfigDict, Field


class ChatRequest(BaseModel):
    profile_id: int | None = None
    session_id: int | None = None  # omit to start a new session
    message: str = Field(min_length=1, max_length=2000)


class ChatMessageOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    sender: str
    text: str
    created_at: datetime.datetime


class ChatResponse(BaseModel):
    session_id: int
    reply: ChatMessageOut


class ChatHistoryResponse(BaseModel):
    session_id: int
    messages: list[ChatMessageOut]
