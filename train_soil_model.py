import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
import matplotlib.pyplot as plt
import seaborn as sns
from scipy.optimize import linprog

# Load the dataset
df = pd.read_csv('soil_dataset.csv')

# Display basic information
print("Dataset Shape:", df.shape)
print("\nFirst few rows:")
print(df.head())
print("\nDataset Info:")
print(df.info())
print("\nMissing Values:")
print(df.isnull().sum())
print("\nClass Distribution:")
print(df['label'].value_counts())

# Separate features and target
X = df.drop('label', axis=1)
y = df['label']

# Encode target labels
le = LabelEncoder()
y_encoded = le.fit_transform(y)

# Split the data
X_train, X_test, y_train, y_test = train_test_split(
    X, y_encoded, test_size=0.2, random_state=42, stratify=y_encoded
)

print(f"\nTraining set size: {X_train.shape[0]}")
print(f"Test set size: {X_test.shape[0]}")

# Scale features
scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

# Train Random Forest Classifier
print("\nTraining Random Forest Classifier...")
rf_model = RandomForestClassifier(
    n_estimators=100,
    random_state=42,
    max_depth=20,
    min_samples_split=5,
    min_samples_leaf=2,
    n_jobs=-1
)
rf_model.fit(X_train_scaled, y_train)

# Make predictions
y_pred = rf_model.predict(X_test_scaled)

# Evaluate the model
print("\n" + "="*50)
print("MODEL EVALUATION")
print("="*50)
accuracy = accuracy_score(y_test, y_pred)
print(f"\nAccuracy: {accuracy:.4f} ({accuracy*100:.2f}%)")

print("\nClassification Report:")
print(classification_report(y_test, y_pred, target_names=le.classes_))

# Confusion Matrix
cm = confusion_matrix(y_test, y_pred)
plt.figure(figsize=(12, 10))
sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', 
            xticklabels=le.classes_.tolist(), yticklabels=le.classes_.tolist())
plt.title('Confusion Matrix')
plt.ylabel('True Label')
plt.xlabel('Predicted Label')
plt.xticks(rotation=45, ha='right')
plt.yticks(rotation=0)
plt.tight_layout()
plt.savefig('confusion_matrix.png', dpi=300, bbox_inches='tight')
print("\nConfusion matrix saved as 'confusion_matrix.png'")

# Feature Importance
feature_importance = pd.DataFrame({
    'feature': X.columns,
    'importance': rf_model.feature_importances_
}).sort_values('importance', ascending=False)

print("\nFeature Importance:")
print(feature_importance)

plt.figure(figsize=(10, 6))
sns.barplot(data=feature_importance, x='importance', y='feature', palette='viridis')
plt.title('Feature Importance')
plt.xlabel('Importance Score')
plt.ylabel('Features')
plt.tight_layout()
plt.savefig('feature_importance.png', dpi=300, bbox_inches='tight')
print("Feature importance plot saved as 'feature_importance.png'")

print("\n" + "="*50)
print("Model training complete!")
print("="*50)


def predict_crop_with_probabilities(N, P, K, temperature, humidity, ph, rainfall):
    """Predict crop type and return top predictions with probabilities"""
    input_data = np.array([[N, P, K, temperature, humidity, ph, rainfall]])
    input_scaled = scaler.transform(input_data)
    prediction = rf_model.predict(input_scaled)
    predicted_crop = le.inverse_transform(prediction)[0]
    
    # Get prediction probabilities
    probs = rf_model.predict_proba(input_scaled)[0]
    
    # Get all crops with their probabilities
    crop_probs = {le.classes_[i]: probs[i] for i in range(len(le.classes_))}
    
    # Sort by probability
    sorted_crops = sorted(crop_probs.items(), key=lambda x: x[1], reverse=True)
    
    return predicted_crop, sorted_crops


def optimize_crop_selection(sorted_crops, crop_prices, total_land=1.0, min_threshold=0.05):
    """
    Use Linear Programming to maximize profit based on:
    - Crop suitability (probability from ML model)
    - Market prices
    - Land constraints
    """
    # Filter crops with probability above threshold
    viable_crops = [(crop, prob) for crop, prob in sorted_crops if prob >= min_threshold]
    
    if not viable_crops:
        print("\nNo viable crops found with sufficient probability.")
        return None
    
    print(f"\nViable crops (probability >= {min_threshold*100}%):")
    for crop, prob in viable_crops:
        print(f"  {crop}: {prob*100:.2f}%")
    
    # Get prices for viable crops
    crop_names = [crop for crop, _ in viable_crops]
    probabilities = [prob for _, prob in viable_crops]
    prices = [crop_prices.get(crop, 0) for crop in crop_names]
    
    # Objective: Maximize (price * probability * land_allocation)
    # We use negative because linprog minimizes
    c = [-price * prob for price, prob in zip(prices, probabilities)]
    
    # Constraint: sum of land allocations <= total_land
    A_ub = [[1] * len(viable_crops)]
    b_ub = [total_land]
    
    # Bounds: each crop allocation between 0 and total_land
    bounds = [(0, total_land) for _ in viable_crops]
    
    # Solve linear programming problem
    result = linprog(c, A_ub=A_ub, b_ub=b_ub, bounds=bounds, method='highs')
    
    if result.success:
        print("\n" + "="*50)
        print("OPTIMAL CROP ALLOCATION (Linear Programming)")
        print("="*50)
        
        total_expected_profit = 0
        allocation_data = []
        
        for i, (crop, prob) in enumerate(viable_crops):
            allocation = result.x[i]
            if allocation > 0.001:  # Show only meaningful allocations
                price = prices[i]
                expected_profit = allocation * price * prob
                total_expected_profit += expected_profit
                
                allocation_data.append({
                    'crop': crop,
                    'allocation': allocation,
                    'probability': prob,
                    'price': price,
                    'expected_profit': expected_profit
                })
                
                print(f"\nCrop: {crop}")
                print(f"  Land Allocation: {allocation*100:.2f}%")
                print(f"  Suitability: {prob*100:.2f}%")
                print(f"  Market Price: ${price:.2f}/unit")
                print(f"  Expected Profit: ${expected_profit:.2f}")
        
        print(f"\n{'='*50}")
        print(f"TOTAL EXPECTED PROFIT: ${total_expected_profit:.2f}")
        print(f"{'='*50}")
        
        return allocation_data
    else:
        print("\nOptimization failed. Please check your inputs.")
        return None


def interactive_prediction():
    """Interactive terminal interface for crop prediction"""
    print("\n" + "="*60)
    print(" "*15 + "CROP PREDICTION SYSTEM")
    print("="*60)
    
    while True:
        try:
            print("\n" + "-"*60)
            print("Enter soil and environmental parameters:")
            print("-"*60)
            
            N = float(input("Nitrogen (N) content (kg/ha): "))
            P = float(input("Phosphorus (P) content (kg/ha): "))
            K = float(input("Potassium (K) content (kg/ha): "))
            temperature = float(input("Temperature (°C): "))
            humidity = float(input("Humidity (%): "))
            ph = float(input("pH level: "))
            rainfall = float(input("Rainfall (mm): "))
            
            # Predict crops
            print("\n" + "="*60)
            print("CROP PREDICTION RESULTS")
            print("="*60)
            
            predicted_crop, sorted_crops = predict_crop_with_probabilities(
                N, P, K, temperature, humidity, ph, rainfall
            )
            
            print(f"\nMost Suitable Crop: {predicted_crop}")
            print(f"\nTop 5 Recommended Crops:")
            for i, (crop, prob) in enumerate(sorted_crops[:5], 1):
                print(f"  {i}. {crop}: {prob*100:.2f}%")
            
            # Ask for optimization
            optimize = input("\nDo you want to optimize for maximum profit? (yes/no): ").strip().lower()
            
            if optimize in ['yes', 'y']:
                print("\n" + "-"*60)
                print("Enter market prices for each crop ($/unit):")
                print("-"*60)
                
                crop_prices = {}
                for crop, prob in sorted_crops:
                    if prob >= 0.05:  # Only ask for crops with >5% probability
                        try:
                            price = float(input(f"Price of {crop}: $"))
                            crop_prices[crop] = price
                        except ValueError:
                            print(f"Invalid price for {crop}, skipping...")
                
                # Ask for total land
                try:
                    total_land = float(input("\nTotal land available (hectares or %): "))
                except ValueError:
                    total_land = 1.0
                    print("Using default: 1.0 unit of land")
                
                # Optimize
                optimize_crop_selection(sorted_crops, crop_prices, total_land)
            
            # Ask to continue
            print("\n" + "-"*60)
            continue_pred = input("\nWould you like to make another prediction? (yes/no): ").strip().lower()
            if continue_pred not in ['yes', 'y']:
                print("\n" + "="*60)
                print("Thank you for using the Crop Prediction System!")
                print("="*60)
                break
                
        except ValueError as e:
            print(f"\nError: Invalid input. Please enter numerical values.")
            print(f"Details: {e}")
        except KeyboardInterrupt:
            print("\n\nExiting...")
            break
        except Exception as e:
            print(f"\nAn error occurred: {e}")


# Start interactive prediction
if __name__ == "__main__":
    interactive_prediction()