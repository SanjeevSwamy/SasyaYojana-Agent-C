"""
Recreate the scaler from your original training data
Run: python recreate_scaler.py
"""

import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
import joblib

# Load your original training dataset
print("Loading training dataset...")
df = pd.read_csv('soil_dataset.csv')  # Change filename if different

# Extract feature columns (adjust column names based on your dataset)
# Common feature names: N, P, K, temperature, humidity, ph, rainfall
feature_columns = ['N', 'P', 'K', 'temperature', 'humidity', 'ph', 'rainfall']

# If your columns have different names, check with:
print(f"Available columns: {df.columns.tolist()}")

# Extract features
X = df[feature_columns].values

# Create and fit the scaler
print(f"Creating scaler with {len(feature_columns)} features...")
scaler = StandardScaler()
scaler.fit(X)

# Save the scaler
joblib.dump(scaler, 'scaler.pkl')
print("✓ Saved scaler.pkl")

# Display scaler parameters for verification
print("\nScaler parameters:")
print(f"  Mean: {scaler.mean_}")
print(f"  Scale (std): {scaler.scale_}")

print("\n✅ Done! Now run: python export_model_for_flutter.py")
