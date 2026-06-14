import json
from typing import List, Dict, Any
from app.services.gemini_service import gemini_service
from app.schemas.resume_schema import InterviewQuestion

class QuestionService:
    @staticmethod
    def generate_questions(
        predicted_role: str,
        resume_skills: List[str],
        missing_skills: List[str],
        projects: List[str]
    ) -> List[InterviewQuestion]:
        
        prompt = f"""
        You are an elite Senior Technical Interviewer hiring for a {predicted_role} position.
        The candidate has the following skills: {', '.join(resume_skills)}
        They are missing these critical skills for the role: {', '.join(missing_skills)}
        Their projects are: {projects[:3]}
        
        Generate exactly 5 highly personalized interview questions for them.
        Rules:
        - 3 questions MUST be about their existing skills and projects.
        - 2 questions MUST test their knowledge on the missing skills or industry expectations.
        - Scale difficulty from Easy to Hard.
        - Categories can be: Technical, Behavioral, System Design.

        Return ONLY a JSON array of objects. Do not use markdown blocks.
        Format:
        [
            {{"question": "How did you...", "category": "Technical", "difficulty": "Medium"}}
        ]
        """

        try:
            response = gemini_service.model.generate_content(prompt)
            text = response.text.strip()
            if text.startswith("```json"):
                text = text[7:]
            if text.endswith("```"):
                text = text[:-3]
                
            raw_questions = json.loads(text.strip())
            
            return [
                InterviewQuestion(
                    question=q.get("question", ""),
                    category=q.get("category", "Technical"),
                    difficulty=q.get("difficulty", "Medium")
                ) for q in raw_questions
            ]
        except Exception as e:
            print(f"Question Generation Error: {e}")
            # Fallback
            return [
                InterviewQuestion(
                    question=f"Can you explain your experience as a {predicted_role}?",
                    category="Behavioral",
                    difficulty="Easy"
                )
            ]

question_service = QuestionService()
