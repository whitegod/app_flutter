# Test Images Guide

## Creating Test Images

To test the Python prototype, you'll need to create sample images with the following requirements:

### Image Setup

1. **Background**: Use a white sheet of paper or white board
2. **Reference Object**: Create a 2cm x 2cm red square
   - Print on paper or cardboard
   - Color it bright red with marker
   - Measure precisely with a ruler

3. **Leaf**: Place a real leaf on the white background
4. **Lighting**: Use natural daylight or even indoor lighting

### Taking the Photo

1. Place leaf flat on white background
2. Place red square next to the leaf (same plane)
3. Hold camera/phone directly overhead
4. Ensure both leaf and square are in focus
5. Take photo from about 30-50 cm distance
6. Ensure good lighting without harsh shadows

### File Organization

Save your test images as:
- `sample_leaf.jpg` - Basic test image
- `test_leaf_1.jpg`, `test_leaf_2.jpg`, etc. - Additional test cases

### Test Scenarios

Create images for different scenarios:

1. **Ideal Conditions**
   - White background
   - Good lighting
   - Flat leaf
   - Clear red reference

2. **Challenging Cases**
   - Slightly curved leaf
   - Multiple leaves (test largest detection)
   - Leaves with holes
   - Different leaf shapes

3. **Reference Object Variations**
   - Different colored references (red, blue, green)
   - Different reference sizes
   - Different backgrounds (black paper)

### Validation

1. Manually measure leaf area:
   - Trace leaf on graph paper
   - Count squares
   - Calculate area

2. Compare with app results:
   - Should be within 3-5% for good images
   - Document confidence scores
   - Note any detection issues

### Example Test Image Specifications

**Good Test Image:**
- Resolution: 1920x1080 or higher
- Format: JPEG or PNG
- Leaf size: 20-60% of image
- Reference: 2-5% of image
- Background: Uniform white
- Lighting: Even, no shadows

## Sample Code for Processing

```python
from leaf_area_calculator import LeafAreaCalculator

calculator = LeafAreaCalculator()

# Test with different settings
result = calculator.calculate_leaf_area(
    image_path="test_leaf_1.jpg",
    reference_type='square_2cm',
    reference_color='red',
    background_color='white',
    visualize=True
)

if result:
    print(f"Leaf Area: {result.leaf_area_cm2:.2f} cm²")
    print(f"Confidence: {result.confidence_score:.2f}")
```

## Troubleshooting Test Images

### Leaf Not Detected
- Increase contrast between leaf and background
- Ensure leaf is fully visible
- Check that leaf isn't too similar to reference object color

### Reference Not Detected
- Make reference object color more distinct
- Ensure reference is fully in frame
- Try a larger reference object

### Low Confidence
- Improve lighting
- Flatten the leaf more
- Ensure leaf takes up 20-60% of frame

### Inaccurate Results
- Verify reference object actual size
- Check that leaf and reference are same distance from camera
- Ensure camera is perpendicular to surface

