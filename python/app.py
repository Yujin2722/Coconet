from ultralytics import YOLO
from flask import Flask, request, jsonify
from PIL import Image
import io
import base64
from collections import Counter

app = Flask(__name__)

# Class ID to name mapping (replace with your model's class names)
CLASS_NAMES = {0: "Cut", 1: "Deformed", 2: "For-Seedling", 3: "Immature", 4: "Rodent Damaged"}

model = YOLO('C:/Users/63963/OneDrive/Desktop/SeedNut Quality/templates/coconet_w/python/best.pt')

@app.route('/detect', methods=['POST'])
def detect_image():
    if 'file' not in request.files:
        return jsonify({'error': 'No file part'}), 400
    file = request.files['file']
    if file.filename == '':
        return jsonify({'error': 'No selected file'}), 400

    img = Image.open(file.stream).convert('RGB')
    results = model(img) 

    predictions = []
    class_counts = Counter()  # To store count of each class

    for result in results:
        for box in result.boxes:
            class_id = int(box.cls.item())
            predictions.append({
                'class_id': class_id,                # Class ID
                'confidence': float(box.conf.item()),  # Confidence score
                'bbox': box.xywh.tolist()           # Bounding box
            })
            class_counts[class_id] += 1  # Increment count for the detected class

    # Map class IDs to class names
    predicted_classes = [CLASS_NAMES[class_id] for class_id in class_counts]

    # Generate annotated image
    annotated_img = results[0].plot()
    annotated_img = Image.fromarray(annotated_img)  
    buffered = io.BytesIO()
    annotated_img.save(buffered, format="PNG")
    annotated_image_base64 = base64.b64encode(buffered.getvalue()).decode("utf-8")

    # Prepare response
    response = {
        'predicted_classes': predicted_classes,    # List of class names
        'class_counts': dict(class_counts),        # Count of each class
        'annotated_image': annotated_image_base64  # Annotated image in base64
    }

    return jsonify(response)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
