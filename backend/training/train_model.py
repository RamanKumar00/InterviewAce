import os
import pandas as pd
from datasets import load_dataset
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report
import joblib

# Ensure models directory exists
MODELS_DIR = os.path.join(os.path.dirname(__file__), '../app/models')
os.makedirs(MODELS_DIR, exist_ok=True)

TARGET_ROLES = {
    "frontend developer": "Frontend Developer",
    "front end developer": "Frontend Developer",
    "react developer": "Frontend Developer",
    "angular developer": "Frontend Developer",
    "backend developer": "Backend Developer",
    "back end developer": "Backend Developer",
    "node developer": "Backend Developer",
    "python developer": "Backend Developer",
    "java developer": "Backend Developer",
    "full stack developer": "Full Stack Developer",
    "fullstack developer": "Full Stack Developer",
    "software engineer": "Full Stack Developer",
    "mobile developer": "Mobile Developer",
    "flutter developer": "Mobile Developer",
    "android developer": "Mobile Developer",
    "ios developer": "Mobile Developer",
    "data scientist": "Data Scientist",
    "machine learning": "Data Scientist",
    "ai engineer": "Data Scientist",
    "devops engineer": "DevOps Engineer",
    "site reliability engineer": "DevOps Engineer",
    "cloud engineer": "DevOps Engineer"
}

def map_title_to_target(title: str) -> str:
    if not title:
        return None
    title_lower = title.lower()
    for key, target in TARGET_ROLES.items():
        if key in title_lower:
            return target
    return None

def main():
    print("Fetching dataset from HuggingFace...")
    # Using a popular open job descriptions dataset
    try:
        dataset = load_dataset("jacob-hugging-face/job-descriptions", split="train")
        df = dataset.to_pandas()
    except Exception as e:
        print(f"Failed to load dataset: {e}")
        print("Fallback to a synthetic minimal dataset to avoid breaking the pipeline...")
        df = pd.DataFrame({
            "position_title": ["Frontend Developer", "Backend Developer", "Full Stack Developer", "Mobile Developer", "Data Scientist", "DevOps Engineer"],
            "job_description": [
                "HTML CSS JavaScript React DOM manipulation Webpack UI UX",
                "Python Django REST API Postgres Docker SQL Server AWS",
                "Node.js React MongoDB Express REST API Fullstack AWS Docker",
                "Flutter Dart iOS Android Firebase Mobile Development UI",
                "Python Pandas Scikit-Learn Machine Learning SQL Tensorflow",
                "AWS Kubernetes Docker CI/CD Jenkins Terraform Linux"
            ]
        })
    
    print(f"Total raw records: {len(df)}")
    
    # Preprocess
    print("Preprocessing and mapping to target roles...")
    df['target_role'] = df['position_title'].apply(map_title_to_target)
    
    # Drop roles that don't match our 6 target categories
    df_filtered = df.dropna(subset=['target_role', 'job_description'])
    
    print(f"Total usable records after mapping: {len(df_filtered)}")
    
    if len(df_filtered) == 0:
        print("Error: No records matched the target roles.")
        return

    X = df_filtered['job_description']
    y = df_filtered['target_role']

    # We want a decent sized dataset for ML, but to run fast we can limit it
    # If the dataset is massive, sample 5000 rows to save RAM and time
    if len(df_filtered) > 5000:
        df_filtered = df_filtered.sample(n=5000, random_state=42)
        X = df_filtered['job_description']
        y = df_filtered['target_role']

    print("Splitting data...")
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    print("Training TF-IDF Vectorizer and Logistic Regression...")
    vectorizer = TfidfVectorizer(max_features=3000, stop_words='english', ngram_range=(1, 2))
    classifier = LogisticRegression(max_iter=1000, class_weight='balanced')

    # Fit Transform
    X_train_vec = vectorizer.fit_transform(X_train)
    classifier.fit(X_train_vec, y_train)

    # Evaluate
    print("Evaluating Model...")
    X_test_vec = vectorizer.transform(X_test)
    y_pred = classifier.predict(X_test_vec)
    print(classification_report(y_test, y_pred))

    # Save models
    vectorizer_path = os.path.join(MODELS_DIR, 'tfidf_vectorizer.pkl')
    classifier_path = os.path.join(MODELS_DIR, 'role_classifier.pkl')
    
    print("Saving .pkl artifacts...")
    joblib.dump(vectorizer, vectorizer_path)
    joblib.dump(classifier, classifier_path)
    
    print(f"Successfully saved to {MODELS_DIR}")

if __name__ == "__main__":
    main()
