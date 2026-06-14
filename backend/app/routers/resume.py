from fastapi import APIRouter, UploadFile, File, HTTPException
from typing import Optional
import datetime

from app.schemas.resume_schema import ResumeAnalysisResponse, ResumeExtraction
from app.services.pdf_service import PDFService
from app.services.gemini_service import gemini_service
from app.services.ml_predictor import ml_predictor
from app.services.ats_service import ats_service
from app.services.skill_gap_service import skill_gap_service
from app.services.question_service import question_service
from app.utils.config import get_db_collection

router = APIRouter(prefix="/api/resume", tags=["Resume Intelligence"])

@router.post("/process", response_model=ResumeAnalysisResponse)
async def process_resume(file: UploadFile = File(...)):
    if not file.filename.endswith('.pdf'):
        raise HTTPException(status_code=400, detail="Only PDF files are supported.")
        
    try:
        # Phase A: Ingestion
        pdf_bytes = await file.read()
        raw_text = PDFService.extract_text_from_pdf(pdf_bytes)
        
        # Phase B: Gemini Extraction
        extraction_data = gemini_service.extract_resume_data(raw_text)
        extraction = ResumeExtraction(**extraction_data)
        
        # Phase C: ML Role Prediction
        resume_content = " ".join(extraction.skills + extraction.projects + extraction.experience)
        role_pred = ml_predictor.predict_role(resume_content)
        
        # Phase E: Skill Gap Analysis
        skill_gap = skill_gap_service.analyze(role_pred.predicted_role, extraction.skills)
        
        # Phase D: ATS Scoring
        ats_score = ats_service.calculate_score(
            extracted_data=extraction_data,
            expected_skills=skill_gap.expected_skills,
            predicted_role=role_pred.predicted_role
        )
        
        # Phase F & G: Recommendations
        recommendations = [f"Consider adding {skill} to your portfolio to match industry expectations for {role_pred.predicted_role}." for skill in skill_gap.missing_skills[:3]]
        if not extraction.projects:
            recommendations.append("Add detailed projects to boost your ATS score significantly.")
            
        # Phase H: Question Generation
        questions = question_service.generate_questions(
            predicted_role=role_pred.predicted_role,
            resume_skills=extraction.skills,
            missing_skills=skill_gap.missing_skills,
            projects=extraction.projects
        )
        
        # Build Final Response
        response = ResumeAnalysisResponse(
            extraction=extraction,
            role_prediction=role_pred,
            ats_score=ats_score,
            skill_gap=skill_gap,
            recommendations=recommendations,
            generated_questions=questions
        )
        
        # Phase I: MongoDB Storage
        try:
            collection = await get_db_collection("resume_analysis")
            document = response.model_dump()
            document["created_at"] = datetime.datetime.now(datetime.timezone.utc)
            await collection.insert_one(document)
        except Exception as db_err:
            print(f"MongoDB Warning: Failed to save record - {db_err}")
        
        return response
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
