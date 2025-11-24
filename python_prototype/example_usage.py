"""
Example usage scenarios for the Leaf Area Calculator
Run this script to see different ways to use the calculator
"""

from leaf_area_calculator import LeafAreaCalculator
import json


def example_1_basic_usage():
    """
    Example 1: Basic usage with default settings
    """
    print("\n" + "="*60)
    print("EXAMPLE 1: Basic Usage")
    print("="*60)
    
    calculator = LeafAreaCalculator()
    
    result = calculator.calculate_leaf_area(
        image_path="sample_leaf.jpg",
        reference_type='square_2cm',
        reference_color='red',
        background_color='white',
        visualize=True
    )
    
    if result:
        print("\n✓ Success!")
        print(json.dumps(result.to_dict(), indent=2))
    else:
        print("\n✗ Measurement failed")


def example_2_custom_reference():
    """
    Example 2: Using a custom reference object
    """
    print("\n" + "="*60)
    print("EXAMPLE 2: Custom Reference Object")
    print("="*60)
    
    calculator = LeafAreaCalculator()
    
    # Let's say you have a custom square of 3cm x 3cm = 9 cm²
    result = calculator.calculate_leaf_area(
        image_path="sample_leaf.jpg",
        reference_type='custom',
        reference_color='blue',  # Blue reference object
        background_color='white',
        custom_ref_size=9.0,  # 9 cm²
        visualize=True
    )
    
    if result:
        print("\n✓ Success!")
        print(f"Leaf Area: {result.leaf_area_cm2:.2f} cm²")
        print(f"Confidence: {result.confidence_score:.2f}")


def example_3_coin_reference():
    """
    Example 3: Using a coin as reference
    """
    print("\n" + "="*60)
    print("EXAMPLE 3: Using a Coin Reference")
    print("="*60)
    
    calculator = LeafAreaCalculator()
    
    # Using a US Quarter
    result = calculator.calculate_leaf_area(
        image_path="sample_leaf.jpg",
        reference_type='coin_quarter',
        reference_color='red',  # You'd paint it red or use red tape
        background_color='white',
        visualize=True
    )
    
    if result:
        print("\n✓ Success!")
        print(f"Leaf Area: {result.leaf_area_cm2:.2f} cm²")


def example_4_black_background():
    """
    Example 4: Leaf on black background
    """
    print("\n" + "="*60)
    print("EXAMPLE 4: Black Background")
    print("="*60)
    
    calculator = LeafAreaCalculator()
    
    result = calculator.calculate_leaf_area(
        image_path="sample_leaf_black_bg.jpg",
        reference_type='square_2cm',
        reference_color='red',
        background_color='black',  # Black background
        visualize=True
    )
    
    if result:
        print("\n✓ Success!")
        print(f"Leaf Area: {result.leaf_area_cm2:.2f} cm²")


def example_5_batch_processing():
    """
    Example 5: Batch process multiple images
    """
    print("\n" + "="*60)
    print("EXAMPLE 5: Batch Processing")
    print("="*60)
    
    calculator = LeafAreaCalculator()
    
    image_files = [
        "sample_leaf_1.jpg",
        "sample_leaf_2.jpg",
        "sample_leaf_3.jpg",
    ]
    
    results = []
    
    for i, image_path in enumerate(image_files, 1):
        print(f"\nProcessing image {i}/{len(image_files)}: {image_path}")
        
        result = calculator.calculate_leaf_area(
            image_path=image_path,
            reference_type='square_2cm',
            reference_color='red',
            background_color='white',
            visualize=False  # Don't show each one
        )
        
        if result:
            results.append(result)
            print(f"  ✓ Leaf Area: {result.leaf_area_cm2:.2f} cm²")
        else:
            print(f"  ✗ Failed")
    
    # Summary statistics
    if results:
        areas = [r.leaf_area_cm2 for r in results]
        avg_area = sum(areas) / len(areas)
        min_area = min(areas)
        max_area = max(areas)
        
        print("\n" + "-"*40)
        print("BATCH SUMMARY")
        print("-"*40)
        print(f"Total processed: {len(results)}/{len(image_files)}")
        print(f"Average area: {avg_area:.2f} cm²")
        print(f"Min area: {min_area:.2f} cm²")
        print(f"Max area: {max_area:.2f} cm²")


def example_6_validation():
    """
    Example 6: Validate accuracy with known area
    """
    print("\n" + "="*60)
    print("EXAMPLE 6: Accuracy Validation")
    print("="*60)
    print("\nMeasure a known shape (e.g., printed circle)")
    print("to validate the app's accuracy.")
    
    calculator = LeafAreaCalculator()
    
    # Let's say you printed a 10cm diameter circle
    # Actual area = π * r² = 3.14159 * 5² = 78.54 cm²
    known_area = 78.54
    
    result = calculator.calculate_leaf_area(
        image_path="test_circle_10cm.jpg",
        reference_type='square_2cm',
        reference_color='red',
        background_color='white',
        visualize=True
    )
    
    if result:
        measured_area = result.leaf_area_cm2
        error = abs(measured_area - known_area)
        percent_error = (error / known_area) * 100
        
        print(f"\nKnown area: {known_area:.2f} cm²")
        print(f"Measured area: {measured_area:.2f} cm²")
        print(f"Error: {error:.2f} cm² ({percent_error:.1f}%)")
        
        if percent_error < 5:
            print("✓ Excellent accuracy!")
        elif percent_error < 10:
            print("~ Good accuracy")
        else:
            print("✗ Poor accuracy - check setup")


def print_menu():
    """Print example menu"""
    print("\n" + "="*60)
    print("LEAF AREA CALCULATOR - EXAMPLE USAGE")
    print("="*60)
    print("\nAvailable examples:")
    print("1. Basic usage (white background, red square)")
    print("2. Custom reference object")
    print("3. Using a coin reference")
    print("4. Black background")
    print("5. Batch processing multiple images")
    print("6. Accuracy validation")
    print("0. Exit")
    print("\nNote: Update image paths in the code to match your files")
    print("="*60)


def main():
    """Main function to run examples"""
    print_menu()
    
    while True:
        try:
            choice = input("\nEnter example number (0-6): ").strip()
            
            if choice == '0':
                print("Exiting...")
                break
            elif choice == '1':
                example_1_basic_usage()
            elif choice == '2':
                example_2_custom_reference()
            elif choice == '3':
                example_3_coin_reference()
            elif choice == '4':
                example_4_black_background()
            elif choice == '5':
                example_5_batch_processing()
            elif choice == '6':
                example_6_validation()
            else:
                print("Invalid choice. Please enter 0-6.")
                
        except KeyboardInterrupt:
            print("\n\nExiting...")
            break
        except Exception as e:
            print(f"\nError: {e}")
            print("Make sure your image files exist!")


if __name__ == "__main__":
    main()

