# Leaf Area Calculator - Python Prototype

This is a Python prototype for testing the computer vision algorithms before implementing them in the mobile app.

## Installation

```bash
pip install -r requirements.txt
```

## Usage

### Basic Usage

```python
from leaf_area_calculator import LeafAreaCalculator

calculator = LeafAreaCalculator()

result = calculator.calculate_leaf_area(
    image_path="path/to/your/leaf_image.jpg",
    reference_type='square_2cm',  # or 'coin_quarter', 'coin_penny', 'credit_card'
    reference_color='red',         # color of your reference object
    background_color='white',      # background color
    visualize=True                 # show results
)

if result:
    print(f"Leaf Area: {result.leaf_area_cm2:.2f} cm²")
    print(f"Confidence: {result.confidence_score:.2f}")
```

### Image Requirements

For accurate measurements, your image should have:

1. **A leaf** placed flat on a solid background (white paper works best)
2. **A reference object** with a known size and distinct color:
   - Red square (2cm x 2cm) - recommended
   - US Quarter coin (2.4cm diameter)
   - Credit card
   - Custom object (specify size)

3. **Good lighting** - even, no harsh shadows
4. **Camera positioned directly overhead** - minimize perspective distortion

### Supported Reference Objects

- `square_2cm`: 2x2 cm square (4 cm²)
- `coin_quarter`: US Quarter (4.52 cm²)
- `coin_penny`: US Penny (2.85 cm²)
- `credit_card`: Standard credit card (46 cm²)
- `custom`: Custom size (specify `custom_ref_size`)

### Color Detection

**Reference Object Colors:**
- `red`: Red objects (default, recommended)
- `green`: Green objects
- `blue`: Blue objects

**Background Colors:**
- `white`: White background (recommended)
- `black`: Black background
- `green`: Detect green leaf on any background (experimental)

## Testing the Prototype

1. Print a 2cm x 2cm red square on paper
2. Place a leaf on white paper next to the red square
3. Take a photo from directly overhead
4. Run the script with your image path

## Algorithm Overview

### Step 1: Pre-processing
- Gaussian blur to reduce noise
- Convert to HSV color space

### Step 2: Reference Object Detection
- Color thresholding in HSV space
- Morphological operations to clean mask
- Find largest contour

### Step 3: Calibration
- Calculate pixels-to-cm² ratio from reference object

### Step 4: Leaf Detection
- Color-based segmentation
- Find largest contour (the leaf)

### Step 5: Area Calculation
- Leaf area (cm²) = Leaf pixels × Calibration factor

### Step 6: Confidence Score
- Based on contour size and shape quality
- Range: 0.0 to 1.0

## Troubleshooting

**Problem:** Reference object not detected
- **Solution:** Ensure the object has a distinct, bright color
- Try adjusting the `reference_color` parameter
- Ensure good lighting

**Problem:** Leaf not detected
- **Solution:** Use a high-contrast background
- Ensure the leaf is fully visible and flat
- Try adjusting the `background_color` parameter

**Problem:** Low confidence score
- **Solution:** 
  - Ensure leaf takes up 20-60% of the image
  - Improve lighting to reduce shadows
  - Flatten the leaf to show its full area

## Next Steps

Once you're satisfied with the algorithm performance:
1. Move to Flutter app development
2. Integrate OpenCV into Flutter using native plugins
3. Add camera functionality and real-time processing
4. Implement database for storing measurements

