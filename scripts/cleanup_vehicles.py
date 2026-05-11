import json
import os

def normalize_name(name):
    """Normalize car name string: clean whitespace, fixed casing."""
    name = name.strip()
    # Normalize multiple spaces
    name = " ".join(name.split())
    # Title case for brand and model usually looks better
    return name

def cleanup():
    input_path = 'assets/data/vehicles.json'
    output_path = 'assets/data/vehicles.json' # Overwrite
    
    if not os.path.exists(input_path):
        print(f"File {input_path} not found.")
        return

    with open(input_path, 'r', encoding='utf-8') as f:
        data = json.load(f)

    raw_brands = data.get('data', {})
    clean_brands = {}

    for brand, models in raw_brands.items():
        clean_brand = normalize_name(brand).upper() # Brands usually all caps is fine or Title
        if clean_brand not in clean_brands:
            clean_brands[clean_brand] = {}
        
        for model, versions in models.items():
            clean_model = normalize_name(model).title()
            if clean_model not in clean_brands[clean_brand]:
                clean_brands[clean_brand][clean_model] = {}
            
            # Map to deduplicate versions by (fuel, conso)
            # key: (fuel, conso), value: best version name
            dedup = {}
            
            for version, specs in versions.items():
                fuel = specs.get('fuel', 'Gazole')
                conso = specs.get('conso', 6.5)
                
                key = (fuel, round(conso, 1)) # Group by fuel and 1 decimal conso
                
                # If we already have this combo, we might want to keep the "nicer" name
                # or just ignore. Here we keep the first one we find.
                if key not in dedup:
                    dedup[key] = {
                        'name': normalize_name(version),
                        'fuel': fuel,
                        'conso': conso
                    }
            
            # Put deduped versions back
            for key, val in dedup.items():
                v_name = val['name']
                clean_brands[clean_brand][clean_model][v_name] = {
                    'fuel': val['fuel'],
                    'conso': val['conso']
                }

    # Add missing entries requested by user
    # Audi A3 8L 1.9 TDI 100ch
    if 'AUDI' not in clean_brands: clean_brands['AUDI'] = {}
    if 'A3' not in clean_brands['AUDI']: clean_brands['AUDI']['A3'] = {}
    clean_brands['AUDI']['A3']['8L 1.9 TDI (100ch)'] = {'fuel': 'Gazole', 'conso': 5.0}

    # Mercedes SLK 200k Kompressor 163ch
    if 'MERCEDES' not in clean_brands: clean_brands['MERCEDES'] = {}
    if 'Classe Slk' not in clean_brands['MERCEDES']: clean_brands['MERCEDES']['Classe Slk'] = {}
    clean_brands['MERCEDES']['Classe Slk']['SLK 200k Kompressor (163ch)'] = {'fuel': 'SP95', 'conso': 8.9}

    result = {
        'fleet_average': data.get('fleet_average', 6.18),
        'data': clean_brands
    }

    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(result, f, ensure_ascii=False, indent=2)

    print(f"Cleanup complete. Output written to {output_path}")

if __name__ == "__main__":
    cleanup()
