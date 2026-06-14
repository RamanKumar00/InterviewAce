<div align="center">
  <img src="https://via.placeholder.com/150/00E5FF/0A0E21?text=IA" alt="InterviewAce Logo" width="120" />
  <h1>InterviewAce 🚀</h1>
  <p><strong>An AI-powered Career Coach, Resume Intelligence Engine, and Personalized Mock Interview Platform.</strong></p>
  
  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white" alt="FastAPI" />
    <img src="https://img.shields.io/badge/scikit_learn-F7931E?style=for-the-badge&logo=scikit-learn&logoColor=white" alt="Scikit-Learn" />
    <img src="https://img.shields.io/badge/MongoDB-4EA94B?style=for-the-badge&logo=mongodb&logoColor=white" alt="MongoDB" />
    <img src="https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker" />
    <img src="https://img.shields.io/badge/Gemini_AI-8E75B2?style=for-the-badge&logo=google&logoColor=white" alt="Gemini" />
  </p>
</div>

---

## 📖 Overview

**InterviewAce** is not just another resume parser—it is a production-grade AI Career Coach. Built for developers, by developers, the platform ingests a user's resume, uses real Machine Learning to predict their ideal job role, calculates a weighted ATS score, identifies critical skill gaps, and dynamically generates a personalized, interactive interview session.

Whether you're preparing for a Frontend, Backend, or DevOps role, InterviewAce adapts to your specific career trajectory.

---

## ✨ Features

- 📄 **Resume Parsing:** High-speed raw text extraction using PyMuPDF.
- 🧠 **Role Prediction:** Logistic Regression + TF-IDF model trained on real job datasets to predict target roles.
- 📊 **ATS Score Calculation:** A weighted, mathematically-driven Applicant Tracking System optimization score.
- 🎯 **Skill Gap Analysis:** Identifies missing technologies based on your predicted role.
- 🤖 **Dynamic Interview Engine:** Generates interactive, stateful interview questions scaling from Easy to Hard.
- 📈 **Resume Intelligence Dashboard:** A beautiful, responsive Flutter dashboard tracking your career readiness.
- 🔐 **Secure Authentication:** OTP-based email verification powered by Supabase and Resend.

---

## 🏗️ Architecture & Project Flow

InterviewAce utilizes a dual-layer intelligence system: **Machine Learning** for classification, and **LLMs (Gemini)** for structured extraction and generative Q&A.

```mermaid
graph TD
    A[Upload PDF Resume] --> B(PyMuPDF Text Extraction)
    B --> C{Gemini AI}
    C -->|Extracts| D[Structured JSON Data]
    
    D --> E(TF-IDF Vectorization)
    E --> F[Logistic Regression]
    F -->|Predicts| G(Target Job Role)
    
    G --> H[ATS Scoring Engine]
    G --> I[Skill Gap Analysis]
    
    H --> J(MongoDB Storage)
    I --> K[Gemini Q&A Engine]
    
    K --> L[Flutter Interactive Interview]
    L --> M(Gemini Evaluator)
    M --> J
```

---

## 🔬 The Machine Learning Pipeline

Unlike basic wrappers that rely entirely on LLMs, InterviewAce integrates a traditional Machine Learning pipeline for rapid, cost-effective, and highly accurate role classification.

- **TF-IDF Vectorization:** We use Term Frequency-Inverse Document Frequency to map raw resume text into numerical vectors, emphasizing unique, high-value technical skills (e.g., "Kubernetes", "Flutter") while minimizing generic noise words.
- **Logistic Regression:** The vectors are passed into a Logistic Regression classifier trained on real-world HuggingFace job description datasets.
- **Confidence Scores:** The model outputs an array of probabilities, giving the user a primary predicted role (e.g., *Full Stack Developer - 92%*) along with alternative career paths.

---

## 📈 The ATS Scoring Engine

The ATS (Applicant Tracking System) Engine does not guess; it calculates. It uses a strict 100-point algorithm to evaluate resume readiness:

| Metric | Weight | Description |
|--------|--------|-------------|
| **Skill Match** | 40% | Overlap between candidate skills and role-expected skills. |
| **Projects** | 20% | Number and complexity of projects listed. |
| **Experience** | 15% | Professional history presence. |
| **Keywords** | 15% | Density of role-specific keywords in project/experience descriptions. |
| **Structure** | 10% | Presence of vital contact information and formatting. |

**Sample Output:**
```json
{
  "total_score": 84,
  "skill_match": 80,
  "project_score": 100,
  "experience_score": 100,
  "keyword_score": 33,
  "structure_score": 100
}
```

---

## 🛠️ Tech Stack

### Frontend (App)
- **Flutter** (Cross-platform UI)
- **Provider** (State Management)
- **Supabase** (Auth & Magic Links)
- **Google Fonts & Lottie** (Typography & Animations)

### Backend (AI Engine)
- **FastAPI** (High-performance async Python framework)
- **Scikit-Learn & Pandas** (Machine Learning Pipeline)
- **PyMuPDF** (Document parsing)
- **Google Generative AI** (Gemini 1.5 Flash integration)
- **Motor** (Async MongoDB Driver)

### DevOps & Database
- **Docker & Docker Compose** (Containerization)
- **MongoDB Atlas** (Cloud Database)

---

## 📂 Project Structure

```text
InterviewAce/
├── lib/                        # Flutter Frontend
│   ├── core/                   # Services, Themes, Providers
│   ├── features/               # Domain-driven feature modules
│   │   ├── auth/               # OTP, Signup, Login
│   │   ├── dashboard/          # Readiness HUD, Roadmaps, Heatmaps
│   │   └── interview/          # Resume Upload, Q&A Flow, Results
│   └── shared/                 # Reusable Neon UI Widgets
│
├── backend/                    # FastAPI + ML Backend
│   ├── app/
│   │   ├── main.py             # Server Entrypoint
│   │   ├── routers/            # API Endpoints (resume.py, interview.py)
│   │   ├── services/           # ML, ATS, Gemini, and Evaluation Logic
│   │   ├── schemas/            # Pydantic validation models
│   │   └── utils/              # MongoDB connection
│   ├── models/                 # Saved .pkl ML artifacts
│   ├── training/               # train_model.py (HuggingFace fetcher)
│   ├── Dockerfile
│   └── docker-compose.yml
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>= 3.0.0)
- Python 3.10+
- Docker Desktop
- Google Gemini API Key
- MongoDB Atlas URI

### 1. Backend Setup (Dockerized)
Navigate to the backend directory and configure your environment:
```bash
cd backend
# Create your .env file
echo "GEMINI_API_KEY=your_key_here" > .env
echo "MONGODB_URI=your_mongo_uri_here" >> .env

# Spin up the FastAPI server
docker-compose up -d --build
```
*The backend will now be live on `http://localhost:8000`.*

### 2. Machine Learning Training (Optional/Local)
To retrain the ML models on the latest dataset:
```bash
cd backend
pip install -r requirements.txt
python training/train_model.py
```

### 3. Frontend Setup
Open a new terminal and run the Flutter application:
```bash
flutter pub get
flutter run
```

---

## 🔌 API Documentation

### 1. Process Resume
`POST /api/resume/process`
Uploads a PDF, extracts data, predicts role, and calculates ATS score.
- **Request:** `multipart/form-data` (File: `file`)
- **Response:**
  ```json
  {
    "extraction": { "skills": ["Flutter", "Python"] },
    "role_prediction": { "predicted_role": "Mobile Developer", "confidence": 92.5 },
    "ats_score": { "total_score": 78 },
    "skill_gap": { "missing_skills": ["Firebase", "Swift"] },
    "generated_questions": [ ... ]
  }
  ```

### 2. Evaluate Interview Answers
`POST /api/interview/evaluate`
Grades the user's interactive answers and provides feedback.
- **Body:** `{ "predicted_role": "Mobile Developer", "answers": [{"question": "...", "user_answer": "..."}] }`
- **Response:**
  ```json
  {
    "overall_score": 85,
    "detailed_feedback": [
      {
        "question": "What is state management?",
        "score_out_of_10": 8,
        "feedback": "Good explanation, but missed Provider.",
        "improved_answer": "..."
      }
    ]
  }
  ```

---

## 📸 Screenshots

| Splash Screen | Authentication | Resume Dashboard | Interview Engine |
|---------------|----------------|------------------|------------------|
| *<img src="https://via.placeholder.com/200x400/0A0E21/00E5FF?text=Splash" alt="Splash"/>* | *<img src="https://via.placeholder.com/200x400/0A0E21/00E5FF?text=OTP+Auth" alt="Auth"/>* | *<img src="https://via.placeholder.com/200x400/0A0E21/00E5FF?text=Dashboard" alt="Dashboard"/>* | *<img src="https://via.placeholder.com/200x400/0A0E21/00E5FF?text=AI+Interview" alt="Interview"/>* |

---

## 🛣️ Future Roadmap

- [ ] **Voice-to-Text Integrations:** Allow candidates to speak their answers using Whisper API.
- [ ] **System Design Board:** Add a canvas for candidates to draw system architecture diagrams.
- [ ] **GitHub Activity Scanner:** Factor public GitHub commits into the ATS score.
- [ ] **Company-Specific Mocks:** Train the prompt engine on real FAANG interview transcripts.

---

## 💡 Commit Message Guide

We follow standard conventional commits to ensure a clean history:
- `feat(auth): implement OTP authentication`
- `feat(ai): add resume intelligence engine`
- `feat(ml): implement TF-IDF role prediction`
- `fix(ui): improve dashboard responsiveness`
- `refactor(backend): optimize FastAPI dependency injection`

---

## 📄 License

This project is licensed under the MIT License.

---
<div align="center">
  <p>Built with ❤️ for developers leveling up their careers.</p>
</div>
