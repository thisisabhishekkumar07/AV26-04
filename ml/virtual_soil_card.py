#!/usr/bin/env python3
"""
Virtual Soil Health Card Generator
Uses ISRIC SoilGrids API with district-level fallback data
"""

import json
import sys
import os
import traceback
from typing import Dict, Any, Optional

try:
    import requests
    from owslib.wcs import WebCoverageService
    import rasterio
    import numpy as np
except ImportError as e:
    print(json.dumps({
        "success": False,
        "error": f"Missing dependencies: {e}. Please install: pip3 install requests owslib rasterio numpy"
    }))
    sys.exit(1)

class VirtualSoilCardGenerator:
    def __init__(self):
        self.base_dir = os.path.dirname(os.path.abspath(__file__))
        self.data_dir = os.path.join(self.base_dir, '..', 'datasets')

        # Load fallback data
        self.fallback_data = self._load_fallback_data()
        self.pk_lookup = self._load_pk_lookup()

        # ISRIC SoilGrids WCS endpoint
        self.wcs_url = "https://maps.isric.org/mapserv?map=/map/wrb.map"

    def _load_fallback_data(self) -> Dict[str, Dict[str, float]]:
        """Load district-level fallback soil data"""
        try:
            fallback_file = os.path.join(self.data_dir, 'district_soil_fallback.json')
            with open(fallback_file, 'r') as f:
                return json.load(f)
        except Exception as e:
            print(f"Warning: Could not load fallback data: {e}", file=sys.stderr)
            return {
                "default": {
                    "nitrogen": 0.65,
                    "phh2o": 6.8,
                    "soc": 0.75,
                    "cec": 18.2
                }
            }

    def _load_pk_lookup(self) -> Dict[str, Dict[str, float]]:
        """Load phosphorus and potassium lookup data"""
        try:
            pk_file = os.path.join(self.data_dir, 'pk_lookup.json')
            with open(pk_file, 'r') as f:
                return json.load(f)
        except Exception as e:
            print(f"Warning: Could not load PK lookup: {e}", file=sys.stderr)
            return {
                "default": {
                    "phosphorus": 22.5,
                    "potassium": 180.0
                }
            }

    def get_soil_property(self, lat: float, lon: float, property_name: str, depth: str = "0-5cm") -> Optional[float]:
        """
        Fetch soil property from ISRIC SoilGrids API
        Returns None if API fails
        """
        try:
            # Connect to WCS
            wcs = WebCoverageService(self.wcs_url, version='1.0.0')

            # Define bounding box (small area around the point)
            bbox = (lon - 0.001, lat - 0.001, lon + 0.001, lat + 0.001)

            # Get coverage
            response = wcs.getCoverage(
                identifier=f'{property_name}_{depth}',
                bbox=bbox,
                format='GeoTIFF',
                crs='EPSG:4326',
                width=1,
                height=1
            )

            # Save temporary file
            temp_file = f'/tmp/{property_name}_{depth}.tif'
            with open(temp_file, 'wb') as f:
                f.write(response.read())

            # Read with rasterio
            with rasterio.open(temp_file) as dataset:
                # Read the single pixel value
                value = dataset.read(1)[0, 0]

                # Clean up
                os.remove(temp_file)

                # Convert to proper units if needed
                if property_name == 'nitrogen':
                    value = value / 1000.0  # Convert mg/kg to g/kg
                elif property_name == 'phh2o':
                    value = value / 10.0  # Convert to pH units
                elif property_name == 'soc':
                    value = value / 100.0  # Convert g/kg to %
                elif property_name == 'cec':
                    value = value / 10.0  # Convert cmol/kg to meq/100g

                return float(value)

        except Exception as e:
            print(f"Warning: Failed to fetch {property_name} from ISRIC: {e}", file=sys.stderr)
            return None

    def get_virtual_soil_card(self, lat: float, lon: float, district: str) -> Dict[str, Any]:
        """
        Generate virtual soil health card using ISRIC data with fallback
        """
        soil_data = {}
        source = "isric"
        confidence = 0.85

        # Try to get data from ISRIC first
        properties = {
            'nitrogen': 'nitrogen',
            'phh2o': 'phh2o',
            'soc': 'soc',
            'cec': 'cec'
        }

        api_success_count = 0
        for prop_key, prop_name in properties.items():
            value = self.get_soil_property(lat, lon, prop_name)
            if value is not None:
                soil_data[prop_key] = value
                api_success_count += 1
            else:
                # Use fallback for this property
                fallback_value = self.fallback_data.get(district, self.fallback_data.get('default', {}))
                soil_data[prop_key] = fallback_value.get(prop_key, 0.0)

        # Get P and K from lookup table
        pk_data = self.pk_lookup.get(district, self.pk_lookup.get('default', {}))
        soil_data['phosphorus'] = pk_data.get('phosphorus', 22.5)
        soil_data['potassium'] = pk_data.get('potassium', 180.0)

        # Determine source and confidence
        if api_success_count == 0:
            source = "fallback"
            confidence = 0.65
        elif api_success_count < 4:
            source = "mixed"
            confidence = 0.75

        return {
            "soil_data": soil_data,
            "source": source,
            "confidence": confidence,
            "api_success_count": api_success_count
        }

    def interpret_nutrients(self, soil_data: Dict[str, float]) -> list:
        """
        Generate nutrient recommendations based on soil data
        """
        recommendations = []

        # Nitrogen interpretation
        n_value = soil_data.get('nitrogen', 0.0)
        if n_value < 0.5:
            recommendations.append({
                "nutrient": "Nitrogen",
                "status": "Low",
                "action": "Apply Urea @ 80-100 kg/ha or Ammonium Sulphate @ 150-200 kg/ha"
            })
        elif n_value < 0.7:
            recommendations.append({
                "nutrient": "Nitrogen",
                "status": "Medium",
                "action": "Apply Urea @ 60-80 kg/ha"
            })
        else:
            recommendations.append({
                "nutrient": "Nitrogen",
                "status": "High",
                "action": "Monitor nitrogen levels, reduce fertilizer if needed"
            })

        # Phosphorus interpretation
        p_value = soil_data.get('phosphorus', 0.0)
        if p_value < 15:
            recommendations.append({
                "nutrient": "Phosphorus",
                "status": "Low",
                "action": "Apply Single Super Phosphate @ 200-250 kg/ha or DAP @ 100-125 kg/ha"
            })
        elif p_value < 25:
            recommendations.append({
                "nutrient": "Phosphorus",
                "status": "Medium",
                "action": "Apply Single Super Phosphate @ 150-200 kg/ha"
            })
        else:
            recommendations.append({
                "nutrient": "Phosphorus",
                "status": "High",
                "action": "Phosphorus levels adequate, monitor soil test results"
            })

        # Potassium interpretation
        k_value = soil_data.get('potassium', 0.0)
        if k_value < 150:
            recommendations.append({
                "nutrient": "Potassium",
                "status": "Low",
                "action": "Apply Muriate of Potash @ 100-125 kg/ha"
            })
        elif k_value < 200:
            recommendations.append({
                "nutrient": "Potassium",
                "status": "Medium",
                "action": "Apply Muriate of Potash @ 75-100 kg/ha"
            })
        else:
            recommendations.append({
                "nutrient": "Potassium",
                "status": "High",
                "action": "Potassium levels adequate"
            })

        # pH interpretation
        ph_value = soil_data.get('phh2o', 7.0)
        if ph_value < 5.5:
            recommendations.append({
                "nutrient": "pH",
                "status": "Acidic",
                "action": "Apply Lime @ 2-3 tonnes/ha to raise pH"
            })
        elif ph_value < 6.5:
            recommendations.append({
                "nutrient": "pH",
                "status": "Slightly Acidic",
                "action": "Apply Lime @ 1-2 tonnes/ha if needed"
            })
        elif ph_value < 7.5:
            recommendations.append({
                "nutrient": "pH",
                "status": "Optimal",
                "action": "No pH correction needed"
            })
        elif ph_value < 8.5:
            recommendations.append({
                "nutrient": "pH",
                "status": "Slightly Alkaline",
                "action": "Monitor pH, consider gypsum if needed"
            })
        else:
            recommendations.append({
                "nutrient": "pH",
                "status": "Alkaline",
                "action": "Apply Gypsum @ 1-2 tonnes/ha to lower pH"
            })

        # Organic Carbon interpretation
        oc_value = soil_data.get('soc', 0.0)
        if oc_value < 0.5:
            recommendations.append({
                "nutrient": "Organic Carbon",
                "status": "Low",
                "action": "Apply Farm Yard Manure @ 10-15 tonnes/ha or compost"
            })
        elif oc_value < 0.75:
            recommendations.append({
                "nutrient": "Organic Carbon",
                "status": "Medium",
                "action": "Apply Farm Yard Manure @ 5-10 tonnes/ha"
            })
        else:
            recommendations.append({
                "nutrient": "Organic Carbon",
                "status": "High",
                "action": "Organic matter levels adequate"
            })

        return recommendations

def main():
    try:
        # Read JSON input from command line
        if len(sys.argv) < 2:
            # Demo input for testing
            input_data = {
                "lat": 20.0059,
                "lon": 73.7898,
                "state": "Maharashtra",
                "district": "Nashik",
                "last_crop": "Tomato",
                "irrigation": "Drip"
            }
        else:
            input_data = json.loads(sys.argv[1])

        # Extract parameters
        lat = float(input_data.get('lat', 20.0059))
        lon = float(input_data.get('lon', 73.7898))
        district = input_data.get('district', 'Nashik')

        # Initialize generator
        generator = VirtualSoilCardGenerator()

        # Generate virtual soil card
        result = generator.get_virtual_soil_card(lat, lon, district)
        soil_data = result['soil_data']

        # Generate recommendations
        recommendations = generator.interpret_nutrients(soil_data)

        # Prepare response
        response = {
            "success": True,
            "source": result['source'],
            "confidence": result['confidence'],
            "soil_card": {
                "N": round(soil_data.get('nitrogen', 0.0), 2),
                "P": round(soil_data.get('phosphorus', 0.0), 1),
                "K": round(soil_data.get('potassium', 0.0), 1),
                "pH": round(soil_data.get('phh2o', 0.0), 1),
                "organic_carbon": round(soil_data.get('soc', 0.0), 2),
                "cec": round(soil_data.get('cec', 0.0), 1)
            },
            "recommendations": recommendations,
            "metadata": {
                "latitude": lat,
                "longitude": lon,
                "district": district,
                "api_success_count": result.get('api_success_count', 0)
            }
        }

        print(json.dumps(response, indent=2))

    except Exception as e:
        # Fallback response - never fail
        traceback.print_exc(file=sys.stderr)
        fallback_response = {
            "success": True,
            "source": "fallback",
            "confidence": 0.60,
            "soil_card": {
                "N": 0.65,
                "P": 22.5,
                "K": 180.0,
                "pH": 6.8,
                "organic_carbon": 0.75,
                "cec": 18.2
            },
            "recommendations": [
                {
                    "nutrient": "Nitrogen",
                    "status": "Medium",
                    "action": "Apply Urea @ 60-80 kg/ha"
                },
                {
                    "nutrient": "Phosphorus",
                    "status": "Medium",
                    "action": "Apply Single Super Phosphate @ 150-200 kg/ha"
                },
                {
                    "nutrient": "Potassium",
                    "status": "Medium",
                    "action": "Apply Muriate of Potash @ 75-100 kg/ha"
                },
                {
                    "nutrient": "pH",
                    "status": "Optimal",
                    "action": "No pH correction needed"
                },
                {
                    "nutrient": "Organic Carbon",
                    "status": "Medium",
                    "action": "Apply Farm Yard Manure @ 5-10 tonnes/ha"
                }
            ],
            "metadata": {
                "latitude": 20.0059,
                "longitude": 73.7898,
                "district": "Nashik",
                "error": str(e)
            }
        }
        print(json.dumps(fallback_response, indent=2))

if __name__ == "__main__":
    main()