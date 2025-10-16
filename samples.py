"""
Generate sample inputs for validation
Run: python generate_samples.py
"""

import joblib
import json
import numpy as np

# Load model and scaler
print("Loading model and scaler...")
rf_model = joblib.load('soil_model.pkl')
scaler = joblib.load('scaler.pkl')

# All possible crop names (from your model)
all_crops = [
    'rice', 'maize', 'chickpea', 'kidneybeans', 'pigeonpeas', 'mothbeans',
    'mungbean', 'blackgram', 'lentil', 'pomegranate', 'banana', 'mango',
    'grapes', 'watermelon', 'muskmelon', 'apple', 'orange', 'papaya',
    'coconut', 'cotton', 'jute', 'coffee'
]

# Sample inputs
sample_inputs = [
    {
        "name": "Sample 1 - High N, Moderate climate",
        "N": 80.0,
        "P": 40.0,
        "K": 40.0,
        "temperature": 25.5,
        "humidity": 80.0,
        "ph": 6.5,
        "rainfall": 200.0
    },
    {
        "name": "Sample 2 - Moderate N, Cool climate",
        "N": 70.0,
        "P": 35.0,
        "K": 30.0,
        "temperature": 18.0,
        "humidity": 60.0,
        "ph": 6.8,
        "rainfall": 80.0
    },
    {
        "name": "Sample 3 - High nutrients, Warm climate",
        "N": 120.0,
        "P": 45.0,
        "K": 50.0,
        "temperature": 28.0,
        "humidity": 70.0,
        "ph": 7.0,
        "rainfall": 100.0
    }
]

print("Generating predictions...")
# Generate predictions
for i, sample in enumerate(sample_inputs):
    print(f"  Processing sample {i+1}...")
    
    features = np.array([[
        sample['N'], sample['P'], sample['K'],
        sample['temperature'], sample['humidity'],
        sample['ph'], sample['rainfall']
    ]])
    
    scaled_features = scaler.transform(features)
    
    # Get prediction - model returns string directly
    prediction = rf_model.predict(scaled_features)[0]
    probabilities = rf_model.predict_proba(scaled_features)[0]
    
    # Convert prediction to string if it's not already
    prediction_str = str(prediction)
    
    sample['expected_prediction'] = prediction_str
    sample['expected_probabilities'] = {
        str(crop): float(prob)
        for crop, prob in zip(rf_model.classes_, probabilities)
    }
    
    # Sort by probability and keep top 5
    sorted_probs = sorted(
        sample['expected_probabilities'].items(),
        key=lambda x: x[1],
        reverse=True
    )[:5]
    sample['expected_probabilities'] = dict(sorted_probs)
    
    print(f"    Predicted: {prediction_str} ({sample['expected_probabilities'][prediction_str]*100:.1f}%)")

# Save
print("\nSaving to flutter_models/sample_inputs.json...")
with open('flutter_models/sample_inputs.json', 'w') as f:
    json.dump(sample_inputs, f, indent=2)

print("✓ Created flutter_models/sample_inputs.json")
print("\n" + "="*60)
print("✅ All files ready for Flutter!")
print("="*60)
print("\nFiles in flutter_models/:")
import os
for filename in sorted(os.listdir('flutter_models')):
    filepath = os.path.join('flutter_models', filename)
    if os.path.isfile(filepath):
        size = os.path.getsize(filepath)
        if size > 1024*1024:
            size_str = f"{size / (1024*1024):.1f} MB"
        elif size > 1024:
            size_str = f"{size / 1024:.1f} KB"
        else:
            size_str = f"{size} bytes"
        print(f"  ✓ {filename:25s} {size_str}")

print("\n" + "="*60)
print("🚀 Next Steps:")
print("="*60)
print("1. cd into your Flutter project (or create one):")
print("   flutter create farmy && cd farmy")
print("\n2. Copy model files:")
print("   mkdir -p assets/flutter_models")
print("   cp ../flutter_models/* assets/flutter_models/")
print("\n3. Update pubspec.yaml and add Dart code")
print("\n4. Run: flutter pub get && flutter run")
print("="*60)
