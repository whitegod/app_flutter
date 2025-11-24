"""
Quick test to verify OpenCV and NumPy installation
"""

import cv2
import numpy as np

print("=" * 60)
print("LEAF AREA CALCULATOR - INSTALLATION TEST")
print("=" * 60)

# Check versions
print(f"\n[OK] OpenCV version: {cv2.__version__}")
print(f"[OK] NumPy version: {np.__version__}")

# Test basic OpenCV functionality
print("\n[OK] Testing OpenCV functionality...")
test_image = np.zeros((100, 100, 3), dtype=np.uint8)
test_image[25:75, 25:75] = [0, 255, 0]  # Green square
hsv = cv2.cvtColor(test_image, cv2.COLOR_BGR2HSV)
print("  - Color conversion: OK")
print("  - Image creation: OK")

# Test NumPy operations
print("\n[OK] Testing NumPy functionality...")
arr = np.array([1, 2, 3, 4, 5])
mean = np.mean(arr)
print(f"  - Array operations: OK (mean={mean})")

print("\n" + "=" * 60)
print("[SUCCESS] ALL TESTS PASSED - Ready to measure leaves!")
print("=" * 60)
print("\nNext steps:")
print("1. Read python_prototype/README.md for usage instructions")
print("2. Prepare a test image (leaf + reference object)")
print("3. Run: python leaf_area_calculator.py")
print("\n" + "=" * 60)

