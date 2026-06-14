import json
from typing import List
from app.services.gemini_service import gemini_service
from app.schemas.resume_schema import InterviewEvaluateRequest, InterviewEvaluationResponse, AnswerFeedback

class EvaluationService:
    @staticmethod
    def evaluate_answers(data: InterviewEvaluateRequest) -> InterviewEvaluationResponse:
        
        # Format the Q&A for the prompt
        qa_text = ""
        for i, ans in enumerate(data.answers):
            qa_text += f"Q{i+1}: {ans.question}\nUser Answer: {ans.user_answer}\n\n"
            
        prompt = f"""
        You are an elite Senior Technical Interviewer evaluating a candidate for a {data.predicted_role} position.
        The candidate has provided the following answers to your interview questions:
        
        {qa_text}
        
        Evaluate their answers critically but constructively.
        Return ONLY valid JSON. Do not use markdown blocks.
        
        Format required exactly:
        {{
            "overall_score": 85,  # An integer out of 100 representing their total interview performance
            "detailed_feedback": [
                {{
                    "question": "The question text",
                    "score_out_of_10": 8,
                    "feedback": "Explain what they did well and what they missed.",
                    "improved_answer": "Provide a golden, ideal answer."
                }}
            ],
            "strong_skills": ["List", "of", "skills", "they", "demonstrated", "well"],
            "skills_to_improve": ["List", "of", "skills", "they", "need", "to", "study", "more"]
        }}
        """

        try:
            response = gemini_service.model.generate_content(prompt)
            text = response.text.strip()
            if text.startswith("```json"):
                text = text[7:]
            if text.endswith("```"):
                text = text[:-3]
                
            raw_eval = json.loads(text.strip())
            
            feedbacks = [
                AnswerFeedback(
                    question=f.get("question", ""),
                    score_out_of_10=f.get("score_out_of_10", 0),
                    feedback=f.get("feedback", ""),
                    improved_answer=f.get("improved_answer", "")
                ) for f in raw_eval.get("detailed_feedback", [])
            ]
            
            return InterviewEvaluationResponse(
                overall_score=raw_eval.get("overall_score", 0),
                detailed_feedback=feedbacks,
                strong_skills=raw_eval.get("strong_skills", []),
                skills_to_improve=raw_eval.get("skills_to_improve", [])
            )
            
        except Exception as e:
            print(f"Evaluation Generation Error: {e}")
            return InterviewEvaluationResponse(
                overall_score=0,
                detailed_feedback=[],
                strong_skills=[],
                skills_to_improve=["Error evaluating answers"]
            )

evaluation_service = EvaluationService()
