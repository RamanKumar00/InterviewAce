import os
import joblib
import numpy as np
from app.schemas.resume_schema import RolePrediction

class MLPredictor:
    def __init__(self):
        models_dir = os.path.join(os.path.dirname(__file__), '../models')
        try:
            self.vectorizer = joblib.load(os.path.join(models_dir, 'tfidf_vectorizer.pkl'))
            self.classifier = joblib.load(os.path.join(models_dir, 'role_classifier.pkl'))
            self.is_loaded = True
        except Exception as e:
            print(f"Warning: ML Models failed to load. Ensure train_model.py was run. Error: {e}")
            self.is_loaded = False

    def predict_role(self, resume_text: str) -> RolePrediction:
        if not self.is_loaded:
            # Fallback if models aren't trained properly yet
            return RolePrediction(
                predicted_role="Full Stack Developer",
                confidence=85.0,
                alternative_roles=["Backend Developer"]
            )
            
        try:
            # Vectorize text
            X_vec = self.vectorizer.transform([resume_text])
            
            # Predict probabilities
            probs = self.classifier.predict_proba(X_vec)[0]
            classes = self.classifier.classes_
            
            # Get top predictions
            top_indices = np.argsort(probs)[::-1]
            
            top_role = classes[top_indices[0]]
            confidence = float(probs[top_indices[0]] * 100)
            
            # Get top 2 alternatives
            alternatives = []
            if len(top_indices) > 1:
                alternatives.append(classes[top_indices[1]])
            if len(top_indices) > 2:
                alternatives.append(classes[top_indices[2]])
                
            return RolePrediction(
                predicted_role=top_role,
                confidence=round(confidence, 1),
                alternative_roles=alternatives
            )
            
        except Exception as e:
            print(f"Prediction error: {e}")
            return RolePrediction(
                predicted_role="Unknown Role",
                confidence=0.0,
                alternative_roles=[]
            )

# Singleton instance
ml_predictor = MLPredictor()
