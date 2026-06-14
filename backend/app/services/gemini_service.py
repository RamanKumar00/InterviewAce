import os
import json
import google.generativeai as genai
from typing import List, Dict, Any

class GeminiService:
    def __init__(self):
        api_key = os.getenv("GEMINI_API_KEY")
        if not api_key:
            print("WARNING: GEMINI_API_KEY is not set.")
        genai.configure(api_key=api_key)
        self.model = genai.GenerativeModel('gemini-1.5-flash')

    def extract_resume_data(self, raw_text: str) -> Dict[str, Any]:
        """
        Extracts structured data from raw resume text using Gemini.
        """
        prompt = f"""
        Analyze this resume text. Return ONLY valid JSON.
        Do not return markdown formatting blocks like ```json.
        Return EXACTLY this structure:
        {{
            "name": "",
            "email": "",
            "phone": "",
            "skills": [],
            "projects": [],
            "experience": [],
            "education": [],
            "certifications": [],
            "strengths": [],
            "weaknesses": []
        }}
        
        Resume Text:
        {raw_text[:15000]}  # Limit token size just in case
        """
        
        try:
            response = self.model.generate_content(prompt)
            # Clean potential markdown wrapping
            text = response.text.strip()
            if text.startswith("```json"):
                text = text[7:]
            if text.endswith("```"):
                text = text[:-3]
                
            return json.loads(text.strip())
        except Exception as e:
            print(f"Gemini Extraction Error: {e}")
            # Fallback empty structure
            return {
                "name": "", "email": "", "phone": "",
                "skills": [], "projects": [], "experience": [],
                "education": [], "certifications": [],
                "strengths": [], "weaknesses": []
            }

gemini_service = GeminiService()
