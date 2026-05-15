import json
import sys
import pandas as pd

WATER_LEVELS = {
    'Low': 1,
    'Medium': 2,
    'High': 3,
    'Very High': 4,
}

RISK_TOLERANCE_ADJUSTMENT = {
    'Low': 1.2,
    'Medium': 1.0,
    'High': 0.85,
}


def load_seed_data():
    return pd.read_csv('datasets/seed_varieties.csv')


def safe_float(value, default=0.0):
    try:
        if value is None:
            return default
        return float(value)
    except (ValueError, TypeError):
        return default


def normalize(value, min_value, max_value):
    if max_value <= min_value:
        return 0.0
    return max(0.0, min(1.0, (value - min_value) / (max_value - min_value)))


def calculate_soil_suitability(variety, soil):
    score = 0.0
    n, p, k, ph = soil['N'], soil['P'], soil['K'], soil['ph']

    if 40 <= n <= 80:
        score += 25
    elif 30 <= n < 40 or 80 < n <= 90:
        score += 15

    if 20 <= p <= 40:
        score += 20
    elif 15 <= p < 20 or 40 < p <= 50:
        score += 10

    if 100 <= k <= 200:
        score += 20
    elif 80 <= k < 100 or 200 < k <= 220:
        score += 10

    if 6.0 <= ph <= 7.2:
        score += 20
    elif 5.8 <= ph < 6.0 or 7.2 < ph <= 7.5:
        score += 10

    if soil.get('organic_carbon', 0) >= 0.7:
        score += 15
    elif 0.5 <= soil.get('organic_carbon', 0) < 0.7:
        score += 8

    if variety.get('disease_resistance', '').lower() == 'high':
        score += 10

    return min(score, 100)


def calculate_climate_risk(weather):
    forecast_rain = safe_float(weather.get('forecastRainfall', 0))
    rainy_days = int(weather.get('rainyDays', 0))
    avg_temp = safe_float(weather.get('temperature', 0))
    monsoon_risk = weather.get('monsoonRisk') or 'Unknown'
    drought_risk = weather.get('droughtRisk') or 'Unknown'

    if monsoon_risk == 'Unknown':
        monsoon_risk = 'High' if forecast_rain >= 140 or rainy_days >= 6 else 'Medium' if forecast_rain >= 70 else 'Low'
    if drought_risk == 'Unknown':
        drought_risk = 'High' if forecast_rain < 25 and avg_temp >= 34 else 'Medium' if forecast_rain < 45 else 'Low'

    return {
        'forecastRainfall': forecast_rain,
        'rainyDays': rainy_days,
        'monsoonRisk': monsoon_risk,
        'droughtRisk': drought_risk,
        'averageTemperature': avg_temp,
    }


def calculate_weather_suitability(variety, weather):
    forecast_rain = weather['forecastRainfall']
    monsoon_risk = weather['monsoonRisk']
    drought_risk = weather['droughtRisk']
    temperature = weather['averageTemperature']

    score = 0.0

    rain_tolerance = variety.get('rain_tolerance', 'Medium')
    if rain_tolerance == 'High' and forecast_rain >= 100:
        score += 30
    elif rain_tolerance == 'Medium' and 50 <= forecast_rain < 120:
        score += 30
    elif rain_tolerance == 'Low' and forecast_rain < 60:
        score += 30
    else:
        score += 10

    if 20 <= temperature <= 32:
        score += 25
    elif 18 <= temperature < 20 or 32 < temperature <= 35:
        score += 15
    else:
        score += 5

    if 40 <= weather.get('humidity', 0) <= 80:
        score += 25
    else:
        score += 10

    if monsoon_risk == 'High' and variety.get('duration_days', 0) > 120:
        score -= 10
    if drought_risk == 'High' and variety.get('water_requirement', '').lower() in ['high', 'very high']:
        score -= 15
    if variety.get('disease_resistance', '').lower() == 'high' and monsoon_risk == 'High':
        score += 10

    return max(0.0, min(score, 100.0))


def calculate_risk_score(variety, weather, water_availability, risk_tolerance):
    risk = 0.0
    duration = int(variety.get('duration_days', 0))
    rain_tolerance = variety.get('rain_tolerance', 'Medium')
    water_requirement = variety.get('water_requirement', 'Medium')
    disease_resistance = variety.get('disease_resistance', 'Medium')
    monsoon_risk = weather['monsoonRisk']
    drought_risk = weather['droughtRisk']

    if duration > 120 and monsoon_risk == 'High':
        risk += 20
    if rain_tolerance.lower() == 'low' and monsoon_risk == 'High':
        risk += 20
    if water_requirement.lower() in ['high', 'very high'] and drought_risk == 'High':
        risk += 25
    if disease_resistance.lower() == 'low' and monsoon_risk == 'High':
        risk += 15
    if water_availability.lower() == 'low' and water_requirement.lower() in ['high', 'very high']:
        risk += 20
    if drought_risk == 'Medium' and water_requirement.lower() in ['high', 'very high']:
        risk += 10

    adjustment = RISK_TOLERANCE_ADJUSTMENT.get(risk_tolerance, 1.0)
    risk *= adjustment
    return min(max(risk, 0.0), 100.0)


def calculate_expected_yield(variety, predicted_yield, soil_score, weather_score, weather):
    base_yield = (safe_float(variety.get('historical_yield', 0)) + safe_float(predicted_yield)) / 2.0
    factor = 0.8 + ((soil_score + weather_score) / 200.0) * 0.4
    duration = int(variety.get('duration_days', 0))
    if weather['monsoonRisk'] == 'High' and duration > 120:
        factor -= 0.12
    if weather['droughtRisk'] == 'High' and variety.get('water_requirement', '').lower() in ['high', 'very high']:
        factor -= 0.15
    return max(0.0, base_yield * factor)


def calculate_profit(expected_yield, variety):
    price = safe_float(variety.get('market_price', 0))
    revenue = expected_yield * 1000.0 * price
    costs = safe_float(variety.get('seed_cost', 0)) + safe_float(variety.get('fertilizer_cost', 0)) + safe_float(variety.get('expected_input_cost', 0))
    return revenue - costs


def build_option(variety, soil_score, weather_score, risk_score, expected_yield, profit, final_score):
    reasoning = [
        f"Soil suitability: {soil_score:.0f}%",
        f"Weather suitability: {weather_score:.0f}%",
        f"Risk score: {risk_score:.0f}%",
        f"Expected profit: ₹{profit:,.0f}",
    ]
    return {
        'variety_name': variety['variety_name'],
        'duration_days': int(variety['duration_days']),
        'expected_yield': round(expected_yield, 2),
        'expected_profit': round(profit, 2),
        'risk_score': round(risk_score, 2),
        'weather_suitability_score': round(weather_score, 2),
        'soil_suitability_score': round(soil_score, 2),
        'score': round(final_score, 2),
        'reasoning': reasoning,
    }


def get_recommendation(crop, soil, weather, predicted_yield, water_availability, risk_tolerance):
    df = load_seed_data()
    crop_varieties = df[df['crop'].str.lower() == crop.lower()]
    if crop_varieties.empty:
        return {'success': False, 'error': 'No varieties found for this crop'}

    forecast = calculate_climate_risk(weather)
    recommendations = []

    for _, variety in crop_varieties.iterrows():
        soil_score = calculate_soil_suitability(variety, soil)
        weather_score = calculate_weather_suitability(variety, forecast)
        risk_score = calculate_risk_score(variety, forecast, water_availability, risk_tolerance)
        expected_yield = calculate_expected_yield(variety, predicted_yield, soil_score, weather_score, forecast)
        profit = calculate_profit(expected_yield, variety)

        profit_score = min(max(profit / 200000.0, 0.0), 1.0) * 100.0
        risk_reduction_score = 100.0 - risk_score
        final_score = 0.4 * profit_score + 0.3 * risk_reduction_score + 0.2 * soil_score + 0.1 * weather_score

        recommendations.append(build_option(variety, soil_score, weather_score, risk_score, expected_yield, profit, final_score))

    recommendations.sort(key=lambda item: item['score'], reverse=True)
    best = recommendations[0]
    alternatives = recommendations[1:]

    return {
        'success': True,
        'weather': {
            'temperature': safe_float(weather.get('temperature', forecast['averageTemperature'])),
            'humidity': int(weather.get('humidity', 0)),
            'forecastRainfall': forecast['forecastRainfall'],
            'rainyDays': int(forecast['rainyDays']),
            'monsoonRisk': forecast['monsoonRisk'],
            'droughtRisk': forecast['droughtRisk'],
        },
        'recommendedVariety': best,
        'alternatives': alternatives,
    }


if __name__ == '__main__':
    input_data = json.load(sys.stdin)
    result = get_recommendation(**input_data)
    print(json.dumps(result))
