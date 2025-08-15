import time
import cv2
from flask import Flask, Response
from flask_cors import CORS
from djitellopy import Tello

app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

drone = Tello()

drone.connect()
drone.streamon()

@app.route('/video')
def video():
    """Stream video from Tello."""
    video_capture = cv2.VideoCapture("udp://192.168.10.3:11111")  # Tello's video stream port (ensure Tello IP is correct)

    def generate():
        while True:
            ret, frame = video_capture.read()
            if not ret:
                continue
            _, jpeg = cv2.imencode('.jpg', frame)
            yield (b'--frame\r\n'
                   b'Content-Type: image/jpeg\r\n\r\n' + jpeg.tobytes() + b'\r\n\r\n')

    return Response(generate(), mimetype='multipart/x-mixed-replace; boundary=frame')

@app.route('/take_picture')
def take_picture():
    """Take a picture and return it."""
    frame = drone.get_frame_read().frame
    _, jpeg = cv2.imencode('.jpg', frame)
    return Response(jpeg.tobytes(), mimetype='image/jpeg')


if __name__ == "__main__":
    app.run(host='0.0.0.0', port=5002)