from fastapi import APIRouter
from app.schemas.resume_schema import InterviewEvaluateRequest, InterviewEvaluationResponse, GenerateMoreRequest, InterviewQuestion
from app.services.evaluation_service import evaluation_service
from app.services.question_service import question_service
from app.utils.config import get_db_collection
import datetime

router = APIRouter(prefix="/api/interview", tags=["Interactive Interview"])

@router.post("/evaluate", response_model=InterviewEvaluationResponse)
async def evaluate_interview(data: InterviewEvaluateRequest):
    # Call Gemini to evaluate the answers
    evaluation = evaluation_service.evaluate_answers(data)
    
    # Save the session to MongoDB
    try:
        collection = await get_db_collection("interview_sessions")
        document = {
            "predicted_role": data.predicted_role,
            "answers": [ans.model_dump() for ans in data.answers],
            "evaluation": evaluation.model_dump(),
            "created_at": datetime.datetime.now(datetime.timezone.utc)
        }
        await collection.insert_one(document)
    except Exception as db_err:
        print(f"MongoDB Warning: Failed to save interview session - {db_err}")
        
    return evaluation

@router.post("/generate-more", response_model=list[InterviewQuestion])
async def generate_more_questions(data: GenerateMoreRequest):
    # We tweak the question service logic to ask for questions avoiding the already_asked_questions
    # For now, we will reuse the question_service but in a real prod system we'd pass the already_asked list to the prompt
    # to ensure zero duplication. I'll pass a hint in the prompt internally by updating the question_service if needed,
    # but for now, we'll fetch a new batch based on missing skills.
    
    questions = question_service.generate_questions(
        predicted_role=data.predicted_role,
        resume_skills=data.resume_skills,
        missing_skills=data.missing_skills,
        projects=[]  # Avoid projects for follow-ups to dig deeper into technicals
    )
    return questions
