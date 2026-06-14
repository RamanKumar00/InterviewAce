from pydantic import BaseModel, Field
from typing import List, Optional

class ResumeExtraction(BaseModel):
    name: Optional[str] = ""
    email: Optional[str] = ""
    phone: Optional[str] = ""
    skills: List[str] = []
    projects: List[str] = []
    experience: List[str] = []
    education: List[str] = []
    certifications: List[str] = []
    strengths: List[str] = []
    weaknesses: List[str] = []

class RolePrediction(BaseModel):
    predicted_role: str
    confidence: float
    alternative_roles: List[str] = []

class AtsScoreBreakdown(BaseModel):
    total_score: int
    skill_match: int
    project_score: int
    experience_score: int
    structure_score: int
    keyword_score: int

class SkillGapAnalysis(BaseModel):
    expected_skills: List[str] = []
    missing_skills: List[str] = []

class InterviewQuestion(BaseModel):
    question: str
    category: str  # Technical, Behavioral, System Design, Weak Area
    difficulty: str

class ResumeAnalysisResponse(BaseModel):
    extraction: ResumeExtraction
    role_prediction: RolePrediction
    ats_score: AtsScoreBreakdown
    skill_gap: SkillGapAnalysis
    recommendations: List[str] = []
    generated_questions: List[InterviewQuestion] = []

# --- New Schemas for Interactive Interview ---

class InterviewAnswer(BaseModel):
    question: str
    user_answer: str

class InterviewEvaluateRequest(BaseModel):
    predicted_role: str
    answers: List[InterviewAnswer]

class AnswerFeedback(BaseModel):
    question: str
    score_out_of_10: int
    feedback: str
    improved_answer: str

class InterviewEvaluationResponse(BaseModel):
    overall_score: int
    detailed_feedback: List[AnswerFeedback]
    strong_skills: List[str]
    skills_to_improve: List[str]

class GenerateMoreRequest(BaseModel):
    predicted_role: str
    resume_skills: List[str]
    missing_skills: List[str]
    already_asked_questions: List[str]
