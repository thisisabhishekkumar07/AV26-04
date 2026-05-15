import json
import sys
from pathlib import Path

import pandas as pd
from joblib import load

ROOT = Path(__file__).resolve().parent
MODEL_PATH = ROOT / 'yield_model.pkl'
RECOMMENDATION_PATH = ROOT.parent / 'datasets' / 'crop_recommendation.csv'

if len(sys.argv) < 2:
    raise SystemExit('Usage: python predict.py "<json_input>"')

input_json = sys.argv[1]
try:
    payload = json.loads(input_json)
except json.JSONDecodeError as exc:
    raise SystemExit(f'Invalid JSON input: {exc}')

required_features = ['N', 'P', 'K', 'ph', 'rainfall', 'temperature', 'humidity']
for feature in required_features:
    if feature not in payload:
        raise SystemExit(f'Missing required feature: {feature}')

features = [float(payload.get(feature, 0)) for feature in required_features]
if not MODEL_PATH.exists():
    raise SystemExit(f'Model file not found at {MODEL_PATH}. Run train_yield_model.py first.')

model = load(MODEL_PATH)
predicted_yield = float(model.predict([features])[0])
if predicted_yield < 0:
    predicted_yield = 0.0

recommended_crop = 'Rice'
profit_per_ton = 30000

if RECOMMENDATION_PATH.exists():
    rec_df = pd.read_csv(RECOMMENDATION_PATH)
    best_score = None
    best_crop = None
    for _, row in rec_df.iterrows():
        score = 0.0
        for key in ['N', 'P', 'K', 'ph', 'rainfall', 'temperature', 'humidity']:
            target = float(row.get(f'ideal_{key}', 0.0))
            value = float(payload.get(key, 0.0))
            if target > 0:
                score += abs(value - target) / target
            else:
                score += abs(value - target)
        if best_score is None or score < best_score:
            best_score = score
            best_crop = row.get('crop')
            profit_per_ton = float(row.get('price_per_ton', profit_per_ton))
    if best_crop:
        recommended_crop = best_crop

profit_estimate = int(round(predicted_yield * profit_per_ton))
output = {
    'predicted_yield': round(predicted_yield, 2),
    'unit': 'tons/hectare',
    'recommended_crop': recommended_crop,
    'profit_estimate': profit_estimate,
}
print(json.dumps(output))
