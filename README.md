# CSE 360 - Introduction to Mobile Robotics

**Due: 5/2/2025 EOD**

## Lab 4: Localizing the Robot

## Objective:

In this lab, you will localize a robot by detecting colored objects in its environment. You'll construct a simple map of your environment, measure the true positions of landmarks, and compare ground-truth robot positions with those estimated via visual sensing.

## Materials

- Moorebot Scout
- A brightly-colored object
- Python or Matlab interface

## Procedure:

### Step 1: Map Construction

1. Create a coordinate system for your test area (e.g., in centimeters, origin at a corner).

2. Place 2-3 distinct colored objects (e.g., orange cone, white pin, colored balls) in known positions within that frame. You will have to measure them with a ruler or some other measurement device.

3. Record the (x, y) position of each object in a table. This is your map.

| Object | x | y |
|--------|---|---|
| Object 1 | 0 | 150 |
| Object 2 | -37  | 135  |
| Object 3 | -77  | 112  |


### Step 2: Data Collection

For three different robot positions:

1. Place the robot at a known location on your map.

2. Capture a screenshot of the robot’s camera view.

3. Use tools (e.g., ruler, iPhone, trigonometry, geometry) to estimate the real-world distance from the robot to visible object(s).

4. Take a screenshot of the robot's POV.

5. Move the robot forward approximately 0.5 meters. Take another screenshot of the robot's POV.

6. Rotate the robot 45 degrees. Take another screenshot of the robot's POV.

7. Move the robot forward approximately 0.5 meters. Take another screenshot of the robot's POV.

After this step, you should have at least 3 total screenshots.

### Step 3: Camera Calibration

1. Use the checkerboard calibration method to calibrate the camera (as covered in the earlier lab).
2. Save your camera matrix and distortion coefficients to correct the robot's images

### Step 4: Write a Localizer

1. Write an EKF localization algorithm to localize your robot. The inputs to this algorithm will be
    1. The robots initial location estimate.
    2. An estimate of the uncertainty in the robot's initial location. How will you estimate this?
    3. The map you made from Step 1
    4. Three corrected snapshots from the robot's camera.
    5. The 3 commands that were given to the robot: move forward 0.5m, rotate 45 degrees, move forward 0.5m.

2. Use your localization algorithm to determine how the robot's uncertainty in its position changes as it moves and observes the various objects.


### Step 5: Analysis

For each of the three positions:

1. Compare true vs. estimated location.
2. Discuss accuracy and possible error sources (e.g., angle estimation, camera distortion, color misdetection).

```
For initial position:
    The true and estimated location are exactly the same.  

For position 1 (move forward 0.5m):
    The estimated distance is slightly shorter than 0.5m (ground truth).
    Uncertainties in calibration, and a little bit of camera distortion.  

For position 2 (rotate 45 degrees):
    The estimated rotation angle is slightly larger than 45 degrees (ground truth).
    During experiment, we rotated the robot manually without precise measurement.
    
For position 3 (move forward 0.5m after rotation):
    The starting point is behind the end point in the previous motion. And the distance of movement is slightly shorter than 0.5m
    This is probably because of errors in angle estimation, as well as the distortion in camera.

```

## Deliverables:

1. Code: Localization routine
2. A graphic showing:
    1. The location of the objects in the map. 
    2. The ground truth location of the robot in each location
    3. The localization estimate for the robot's location and uncertainty (plot the covariance matrix as an oval in the map)
3. Camera Frames:
    - Raw frame from the camera.
    - Undistorted frames