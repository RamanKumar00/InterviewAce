from typing import List, Tuple
from app.schemas.resume_schema import SkillGapAnalysis

class SkillGapService:
    # A lightweight mapping of expected skills per role.
    # In a full production system, this would be fetched from a DB.
    EXPECTED_SKILLS_MAP = {
        "Frontend Developer": ["React", "JavaScript", "TypeScript", "CSS", "HTML", "Redux", "Webpack"],
        "Backend Developer": ["Node.js", "Python", "SQL", "MongoDB", "REST API", "Docker", "AWS"],
        "Full Stack Developer": ["React", "Node.js", "MongoDB", "AWS", "Docker", "System Design", "Git"],
        "Mobile Developer": ["Flutter", "Dart", "Swift", "Kotlin", "Firebase", "State Management", "REST API"],
        "Data Scientist": ["Python", "Pandas", "Scikit-Learn", "SQL", "Machine Learning", "TensorFlow"],
        "DevOps Engineer": ["Docker", "Kubernetes", "AWS", "CI/CD", "Linux", "Terraform", "Jenkins"]
    }

    @classmethod
    def analyze(cls, predicted_role: str, resume_skills: List[str]) -> SkillGapAnalysis:
        expected = cls.EXPECTED_SKILLS_MAP.get(predicted_role, ["Git", "Communication", "Problem Solving"])
        
        resume_skills_lower = [s.lower() for s in resume_skills]
        
        missing = []
        for skill in expected:
            if not any(skill.lower() in rs for rs in resume_skills_lower):
                missing.append(skill)
                
        return SkillGapAnalysis(
            expected_skills=expected,
            missing_skills=missing
        )

skill_gap_service = SkillGapService()
