import json
import re
import sys
from pathlib import Path

from easyocr import Reader
from PIL import Image

try:
    from pdf2image import convert_from_path
except ImportError:
    convert_from_path = None

ROOT = Path(__file__).resolve().parent

PATTERNS = {
    'N': [r'\bN\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)\b', r'Nitrogen\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)'],
    'P': [r'\bP\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)\b', r'Phosphorus\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)'],
    'K': [r'\bK\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)\b', r'Potassium\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)'],
    'ph': [r'\bph\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)\b', r'pH\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)'],
    'organic_carbon': [
        r'Organic\s*Carbon\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)',
        r'Organic\s*C\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)',
    ],
}


def convert_pdf(pdf_path: Path) -> Path:
    if convert_from_path is None:
        raise RuntimeError('pdf2image is required for PDF extraction.')

    images = convert_from_path(str(pdf_path), first_page=1, last_page=1, dpi=220)
    if not images:
        raise RuntimeError('Could not convert PDF to image.')
    output_image = pdf_path.with_suffix('.png')
    images[0].save(output_image, 'PNG')
    return output_image


def extract_text(file_path: Path) -> str:
    if file_path.suffix.lower() == '.pdf':
        if convert_from_path is None:
            raise RuntimeError('pdf2image is not installed. Install dependencies and try again.')
        file_path = convert_pdf(file_path)

    image = Image.open(file_path).convert('RGB')
    reader = Reader(['en'], gpu=False)
    results = reader.readtext(image, detail=0)
    return '\n'.join(results)


def parse_values(text: str) -> dict:
    output = {
        'N': 0,
        'P': 0,
        'K': 0,
        'ph': 0.0,
        'organic_carbon': 0.0,
    }
    normalized = text.replace('\n', ' ').replace('\r', ' ')

    for key, patterns in PATTERNS.items():
        for pattern in patterns:
            match = re.search(pattern, normalized, flags=re.IGNORECASE)
            if match:
                value_text = match.group(1)
                try:
                    if key in ['ph', 'organic_carbon']:
                        output[key] = float(value_text)
                    else:
                        output[key] = int(float(value_text))
                except ValueError:
                    continue
                break

    if output['ph'] == 0.0:
        guess = re.search(r'\b([4-9](?:\.[0-9])?)\b', normalized)
        if guess:
            try:
                output['ph'] = float(guess.group(1))
            except ValueError:
                pass

    return output


def main():
    if len(sys.argv) < 2:
        raise SystemExit('Usage: python extract_soil_data.py <file_path>')

    file_path = Path(sys.argv[1])
    if not file_path.exists():
        raise SystemExit(f'File does not exist: {file_path}')

    text = extract_text(file_path)
    extracted = parse_values(text)
    print(json.dumps(extracted))


if __name__ == '__main__':
    main()
