import math
from typing import List, Dict, Any
from app.schemas.resume_schema import AtsScoreBreakdown

class ATSService:
    @staticmethod
    def calculate_score(
        extracted_data: Dict[str, Any], 
        expected_skills: List[str], 
        predicted_role: str
    ) -> AtsScoreBreakdown:
        # 1. Skill Match (40%)
        resume_skills = [s.lower() for s in extracted_data.get('skills', [])]
        expected_lower = [s.lower() for s in expected_skills]
        
        if not expected_lower:
            skill_score = 40
        else:
            matches = sum(1 for skill in expected_lower if any(skill in rs for rs in resume_skills))
            skill_percentage = matches / len(expected_lower)
            skill_score = int(math.ceil(skill_percentage * 40))

        # 2. Projects (20%)
        # Simple heuristic: 1 project = 10%, 2+ projects = 20%
        project_count = len(extracted_data.get('projects', []))
        if project_count >= 2:
            project_score = 20
        elif project_count == 1:
            project_score = 10
        else:
            project_score = 0

        # 3. Experience (15%)
        # Heuristic: Has experience = 15%
        exp_count = len(extracted_data.get('experience', []))
        experience_score = 15 if exp_count > 0 else 0

        # 4. Resume Structure (10%)
        # Check Name, Email, Phone, Skills, Education
        structure_pts = 0
        if extracted_data.get('name'): structure_pts += 2
        if extracted_data.get('email'): structure_pts += 2
        if extracted_data.get('phone'): structure_pts += 2
        if extracted_data.get('skills'): structure_pts += 2
        if extracted_data.get('education'): structure_pts += 2
        structure_score = min(10, structure_pts)

        # 5. Keyword Match (15%)
        # Simplification: Compare if role string is in projects or experience
        keyword_score = 0
        role_words = predicted_role.lower().split()
        resume_text = " ".join(extracted_data.get('projects', []) + extracted_data.get('experience', [])).lower()
        
        if any(word in resume_text for word in role_words):
            keyword_score = 15
        else:
            keyword_score = 5 # baseline

        total_score = skill_score + project_score + experience_score + structure_score + keyword_score

        return AtsScoreBreakdown(
            total_score=total_score,
            skill_match=int((skill_score/40)*100) if skill_score else 0,
            project_score=int((project_score/20)*100) if project_score else 0,
            experience_score=int((experience_score/15)*100) if experience_score else 0,
            structure_score=int((structure_score/10)*100) if structure_score else 0,
            keyword_score=int((keyword_score/15)*100) if keyword_score else 0
        )

ats_service = ATSService()
