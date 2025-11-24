"""
Leaf Area Measurement - Python Prototype
This script implements the core computer vision logic for measuring leaf area
using a reference object for calibration.
"""

import cv2
import numpy as np
from dataclasses import dataclass
from typing import Tuple, Optional
import json
from datetime import datetime


@dataclass
class MeasurementResult:
    """Store measurement results with metadata"""
    leaf_area_cm2: float
    leaf_area_pixels: int
    reference_area_pixels: int
    calibration_factor: float
    timestamp: str
    confidence_score: float
    
    def to_dict(self):
        return {
            'leaf_area_cm2': round(self.leaf_area_cm2, 2),
            'leaf_area_pixels': self.leaf_area_pixels,
            'reference_area_pixels': self.reference_area_pixels,
            'calibration_factor': self.calibration_factor,
            'timestamp': self.timestamp,
            'confidence_score': round(self.confidence_score, 2)
        }


class LeafAreaCalculator:
    """
    Core class for leaf area measurement using computer vision.
    Supports multiple segmentation methods and reference object calibration.
    """
    
    def __init__(self):
        # Pre-defined reference objects (name: size in cm²)
        self.reference_objects = {
            'coin_quarter': 4.52,  # US Quarter: 2.4cm diameter
            'coin_penny': 2.85,    # US Penny: 1.9cm diameter
            'credit_card': 46.0,   # Standard credit card: 8.56 x 5.398 cm
            'square_2cm': 4.0,     # 2cm x 2cm square
            'custom': 0.0          # User-defined
        }
    
    def preprocess_image(self, image: np.ndarray) -> Tuple[np.ndarray, np.ndarray]:
        """
        Pre-process the image for segmentation.
        Returns: (processed_image, hsv_image)
        """
        # Apply Gaussian blur to reduce noise
        blurred = cv2.GaussianBlur(image, (5, 5), 0)
        
        # Convert to HSV color space (better for color-based segmentation)
        hsv = cv2.cvtColor(blurred, cv2.COLOR_BGR2HSV)
        
        return blurred, hsv
    
    def segment_by_color(self, hsv_image: np.ndarray, 
                        lower_bound: np.ndarray, 
                        upper_bound: np.ndarray) -> np.ndarray:
        """
        Segment objects by color thresholding in HSV space.
        """
        mask = cv2.inRange(hsv_image, lower_bound, upper_bound)
        
        # Morphological operations to clean up the mask
        kernel = np.ones((5, 5), np.uint8)
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
        mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
        
        return mask
    
    def detect_reference_object(self, hsv_image: np.ndarray, 
                               color_type: str = 'red') -> Tuple[int, np.ndarray]:
        """
        Detect reference object by color.
        Returns: (area_in_pixels, contour)
        """
        if color_type == 'red':
            # Red has two ranges in HSV
            lower_red1 = np.array([0, 100, 100])
            upper_red1 = np.array([10, 255, 255])
            lower_red2 = np.array([160, 100, 100])
            upper_red2 = np.array([180, 255, 255])
            
            mask1 = cv2.inRange(hsv_image, lower_red1, upper_red1)
            mask2 = cv2.inRange(hsv_image, lower_red2, upper_red2)
            mask = mask1 + mask2
            
        elif color_type == 'green':
            lower_green = np.array([40, 40, 40])
            upper_green = np.array([80, 255, 255])
            mask = cv2.inRange(hsv_image, lower_green, upper_green)
            
        elif color_type == 'blue':
            lower_blue = np.array([100, 100, 100])
            upper_blue = np.array([130, 255, 255])
            mask = cv2.inRange(hsv_image, lower_blue, upper_blue)
        
        else:
            raise ValueError(f"Unsupported color type: {color_type}")
        
        # Clean up mask
        kernel = np.ones((5, 5), np.uint8)
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
        mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
        
        # Find contours
        contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, 
                                       cv2.CHAIN_APPROX_SIMPLE)
        
        if not contours:
            return 0, None
        
        # Get the largest contour (should be the reference object)
        largest_contour = max(contours, key=cv2.contourArea)
        area = cv2.contourArea(largest_contour)
        
        return int(area), largest_contour
    
    def detect_leaf_simple(self, hsv_image: np.ndarray, 
                          background_color: str = 'white') -> Tuple[int, np.ndarray]:
        """
        Detect leaf using simple color thresholding.
        Assumes leaf is on a solid background.
        Returns: (area_in_pixels, contour)
        """
        if background_color == 'white':
            # Invert: select everything that's NOT white
            lower_bound = np.array([0, 0, 0])
            upper_bound = np.array([180, 255, 200])
            mask = cv2.inRange(hsv_image, lower_bound, upper_bound)
            
        elif background_color == 'black':
            # Select everything that's NOT black
            lower_bound = np.array([0, 0, 50])
            upper_bound = np.array([180, 255, 255])
            mask = cv2.inRange(hsv_image, lower_bound, upper_bound)
        
        else:
            # Green leaf detection (general)
            lower_bound = np.array([25, 40, 40])
            upper_bound = np.array([85, 255, 255])
            mask = cv2.inRange(hsv_image, lower_bound, upper_bound)
        
        # Morphological operations
        kernel = np.ones((7, 7), np.uint8)
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
        mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
        
        # Find contours
        contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, 
                                       cv2.CHAIN_APPROX_SIMPLE)
        
        if not contours:
            return 0, None
        
        # Get the largest contour (should be the leaf)
        largest_contour = max(contours, key=cv2.contourArea)
        area = cv2.contourArea(largest_contour)
        
        return int(area), largest_contour
    
    def calculate_leaf_area(self, image_path: str, 
                           reference_type: str = 'square_2cm',
                           reference_color: str = 'red',
                           background_color: str = 'white',
                           custom_ref_size: float = 0.0,
                           visualize: bool = True) -> Optional[MeasurementResult]:
        """
        Main method to calculate leaf area from an image.
        
        Args:
            image_path: Path to the image file
            reference_type: Type of reference object
            reference_color: Color of the reference object
            background_color: Background color for leaf detection
            custom_ref_size: Custom reference size in cm² (if reference_type='custom')
            visualize: Whether to display the results
            
        Returns:
            MeasurementResult object or None if detection fails
        """
        # Load image
        image = cv2.imread(image_path)
        if image is None:
            print(f"Error: Could not load image from {image_path}")
            return None
        
        # Pre-process
        blurred, hsv = self.preprocess_image(image)
        
        # Detect reference object
        ref_area_pixels, ref_contour = self.detect_reference_object(hsv, reference_color)
        
        if ref_area_pixels == 0:
            print("Error: Could not detect reference object")
            return None
        
        # Get reference object real-world size
        if reference_type == 'custom':
            ref_real_area_cm2 = custom_ref_size
        else:
            ref_real_area_cm2 = self.reference_objects.get(reference_type, 0.0)
        
        if ref_real_area_cm2 == 0:
            print("Error: Invalid reference object type")
            return None
        
        # Calculate calibration factor
        calibration_factor = ref_real_area_cm2 / ref_area_pixels
        
        # Detect leaf
        leaf_area_pixels, leaf_contour = self.detect_leaf_simple(hsv, background_color)
        
        if leaf_area_pixels == 0:
            print("Error: Could not detect leaf")
            return None
        
        # Calculate leaf area in cm²
        leaf_area_cm2 = leaf_area_pixels * calibration_factor
        
        # Calculate confidence score (based on contour quality)
        confidence = self._calculate_confidence(leaf_contour, image.shape)
        
        # Create result
        result = MeasurementResult(
            leaf_area_cm2=leaf_area_cm2,
            leaf_area_pixels=leaf_area_pixels,
            reference_area_pixels=ref_area_pixels,
            calibration_factor=calibration_factor,
            timestamp=datetime.now().isoformat(),
            confidence_score=confidence
        )
        
        # Visualize if requested
        if visualize:
            self._visualize_result(image, leaf_contour, ref_contour, result)
        
        return result
    
    def _calculate_confidence(self, contour: np.ndarray, image_shape: Tuple) -> float:
        """
        Calculate confidence score based on contour properties.
        Returns a score between 0 and 1.
        """
        if contour is None:
            return 0.0
        
        # Check if contour is reasonably sized (not too small, not too large)
        area = cv2.contourArea(contour)
        image_area = image_shape[0] * image_shape[1]
        area_ratio = area / image_area
        
        # Ideal: leaf takes up 20-60% of image
        if 0.2 <= area_ratio <= 0.6:
            size_score = 1.0
        elif 0.1 <= area_ratio < 0.2 or 0.6 < area_ratio <= 0.7:
            size_score = 0.7
        else:
            size_score = 0.4
        
        # Check contour smoothness (perimeter vs area)
        perimeter = cv2.arcLength(contour, True)
        circularity = 4 * np.pi * area / (perimeter ** 2) if perimeter > 0 else 0
        
        # Leaves typically have circularity between 0.3 and 0.8
        if 0.3 <= circularity <= 0.8:
            shape_score = 1.0
        else:
            shape_score = 0.6
        
        # Combined confidence
        confidence = (size_score + shape_score) / 2
        
        return min(max(confidence, 0.0), 1.0)
    
    def _visualize_result(self, image: np.ndarray, leaf_contour: np.ndarray,
                         ref_contour: np.ndarray, result: MeasurementResult):
        """
        Display the result with contours overlaid.
        """
        # Create a copy for drawing
        output = image.copy()
        
        # Draw leaf contour in green
        if leaf_contour is not None:
            cv2.drawContours(output, [leaf_contour], -1, (0, 255, 0), 3)
        
        # Draw reference contour in red
        if ref_contour is not None:
            cv2.drawContours(output, [ref_contour], -1, (0, 0, 255), 3)
        
        # Add text with results
        text = f"Leaf Area: {result.leaf_area_cm2:.2f} cm²"
        cv2.putText(output, text, (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 
                   1, (255, 255, 255), 2)
        
        confidence_text = f"Confidence: {result.confidence_score:.2f}"
        cv2.putText(output, confidence_text, (10, 70), cv2.FONT_HERSHEY_SIMPLEX, 
                   0.8, (255, 255, 255), 2)
        
        # Resize if image is too large
        height, width = output.shape[:2]
        if height > 800:
            scale = 800 / height
            new_width = int(width * scale)
            output = cv2.resize(output, (new_width, 800))
        
        # Display
        cv2.imshow('Leaf Area Measurement', output)
        cv2.waitKey(0)
        cv2.destroyAllWindows()


def main():
    """
    Example usage of the LeafAreaCalculator
    """
    calculator = LeafAreaCalculator()
    
    # Example: Measure leaf area
    # You'll need to provide your own image path
    image_path = "sample_leaf.jpg"
    
    print("Leaf Area Calculator - Python Prototype")
    print("=" * 50)
    print("\nMake sure your image contains:")
    print("1. A leaf on a solid background (white recommended)")
    print("2. A reference object with a distinct color (red square recommended)")
    print("\nProcessing image...")
    
    result = calculator.calculate_leaf_area(
        image_path=image_path,
        reference_type='square_2cm',
        reference_color='red',
        background_color='white',
        visualize=True
    )
    
    if result:
        print("\n✓ Measurement successful!")
        print(json.dumps(result.to_dict(), indent=2))
    else:
        print("\n✗ Measurement failed. Please check your image.")


if __name__ == "__main__":
    main()

