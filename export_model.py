import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
import matplotlib.pyplot as plt
import seaborn as sns
from scipy.optimize import linprog
import joblib

# ========= 0. Config =========
DATA_PATH = 'soil_dataset.csv'
MODEL_OUT = 'model.pkl'

# ========= 1. DATA LOAD =========
df = pd.read_csv(DATA_PATH)
print("\nData Shape:", df.shape)
print("\nFirst rows:\n", df.head())
print("\nLabel distribution:\n", df['label'].value_counts())
print("\nMissing values:\n", df.isnull().sum())
print("\nFeatures:", list(df.columns))

# ========= 2. PREPROCESS =========
X = df.drop('label', axis=1)
y = df['label']
le = LabelEncoder()
y_encoded = le.fit_transform(y)

# ======= 3. SPLIT =========
X_train, X_test, y_train, y_test = train_test_split(
    X, y_encoded, test_size=0.2, random_state=42, stratify=y_encoded
)
print(f"\nTrain size: {X_train.shape[0]} | Test size: {X_test.shape[0]}")

# ======= 4. SCALE =========
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

# ======= 5. TRAIN RF =========
rf_model = RandomForestClassifier(
    n_estimators=100,
    max_depth=20,
    min_samples_split=5,
    min_samples_leaf=2,
    random_state=42,
    n_jobs=-1,
)
print("\nTraining Random Forest ...")
rf_model.fit(X_train_scaled, y_train)
print("Done.")

# ======= 6. EVALUATE =========
y_pred = rf_model.predict(X_test_scaled)
acc = accuracy_score(y_test, y_pred)
print(f"\nAccuracy: {acc:.4f} ({acc*100:.2f}%)\n")
print("Classification report:\n", classification_report(y_test, y_pred, target_names=le.classes_))

cm = confusion_matrix(y_test, y_pred)
plt.figure(figsize=(12, 10))
sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=le.classes_, yticklabels=le.classes_)
plt.title('Confusion Matrix')
plt.xlabel('Predicted'); plt.ylabel('True')
plt.xticks(rotation=45); plt.tight_layout()
plt.savefig('confusion_matrix.png', dpi=300)
print("Confusion matrix saved.")

fi = pd.DataFrame({'feature': X.columns,'importance':rf_model.feature_importances_}).sort_values('importance', ascending=False)
print("\nFeature Importance:\n", fi)
plt.figure(figsize=(10,6))
sns.barplot(data=fi, x='importance', y='feature')
plt.title('Feature Importance')
plt.tight_layout(); plt.savefig('feature_importance.png', dpi=300)
print("Feature importance plot saved.")

print("\n" + "="*50)
print("Model training complete!")
print("="*50)

# ======= 7. INTERACTIVE PREDICT =========
def predict_crop_with_probabilities(N, P, K, temperature, humidity, ph, rainfall):
    input_data = np.array([[N, P, K, temperature, humidity, ph, rainfall]])
    input_scaled = scaler.transform(input_data)
    prediction = rf_model.predict(input_scaled)
    predicted_crop = le.inverse_transform(prediction)[0]
    probs = rf_model.predict_proba(input_scaled)[0]
    crop_probs = {le.classes_[i]: probs[i] for i in range(len(le.classes_))}
    sorted_crops = sorted(crop_probs.items(), key=lambda x: x[1], reverse=True)
    return predicted_crop, sorted_crops

# ======= 8. MANUAL EXTREME INPUT TESTS =========
print("\n--- MANUAL TESTS: Predicting on Extreme and Random Inputs ---\n")

test_inputs = [
    [90, 42, 43, 21, 82, 6.5, 200],        # rice-like (normal)
    [10, 10, 10, 12, 30, 5.0, 25],         # cold/acidic/poor
    [130, 110, 190, 40, 98, 9.4, 295],     # high/high/hot/alkaline
    [50, 70, 40, 21, 80, 6.5, 190]         # alternate
]
for i, x in enumerate(test_inputs, 1):
    pred, ranked = predict_crop_with_probabilities(*x)
    print(f"Test {i}: {x}")
    print(f"Predicted: {pred}")
    print("Top 5:", [(c, round(p*100,1)) for c,p in ranked[:5]])

# ========= 9. EXPORT FOR FLUTTER =========
joblib.dump({'model': rf_model, 'scaler': scaler, 'label_encoder': le}, MODEL_OUT)
print("\nTrained model exported to 'model.pkl'. Use export_model_for_flutter.py for Flutter integration!")
