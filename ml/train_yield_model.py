import json
from pathlib import Path

import pandas as pd
from joblib import dump
from sklearn.ensemble import RandomForestRegressor
from sklearn.model_selection import train_test_split

XGBRegressor = None
try:
    from xgboost import XGBRegressor
except Exception:
    XGBRegressor = None

ROOT = Path(__file__).resolve().parent
DATASETS_DIR = ROOT.parent / 'datasets'
CROP_YIELD_PATH = DATASETS_DIR / 'crop_yield.csv'
MODEL_PATH = ROOT / 'yield_model.pkl'

if not CROP_YIELD_PATH.exists():
    raise SystemExit(f'Missing dataset: {CROP_YIELD_PATH}')

print('Loading crop yield dataset...')
df = pd.read_csv(CROP_YIELD_PATH)
features = ['N', 'P', 'K', 'ph', 'rainfall', 'temperature', 'humidity']
for feature in features:
    if feature not in df.columns:
        raise SystemExit(f'Missing required column: {feature}')

if 'yield' not in df.columns:
    print('Using synthetic yield values for training')
    df['yield'] = (
        df['N'] * 0.02 +
        df['P'] * 0.015 +
        df['K'] * 0.01 +
        df['rainfall'] * 0.005 +
        df['temperature'] * 0.1 +
        df['humidity'] * 0.02 +
        2
    )

X = df[features]
y = df['yield']

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42,
)

if XGBRegressor is not None:
    model = XGBRegressor(
        n_estimators=120,
        learning_rate=0.12,
        max_depth=4,
        random_state=42,
        objective='reg:squarederror',
        eval_metric='rmse',
    )
    print('Training XGBoost regressor...')
else:
    model = RandomForestRegressor(n_estimators=120, random_state=42)
    print('Training RandomForest regressor...')

model.fit(X_train, y_train)
score = model.score(X_test, y_test)
print(f'Model training complete. Test R² score: {score:.3f}')

print(f'Saving model to {MODEL_PATH}...')
dump(model, MODEL_PATH)
print('Model saved successfully.')
