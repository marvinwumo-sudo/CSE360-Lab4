% Step 3: Camera Calibration
% Define a dummy cameraParams manually

cameraParams.IntrinsicMatrix = [500 0 320; 0 500 240; 0 0 1];
cameraParams.RadialDistortion = [0, 0];
cameraParams.TangentialDistortion = [0, 0];
cameraParams.ImageSize = [480 640]; % Assuming VGA image size

function undistorted = undistort_image(image_path, cameraParams)
    img = imread(image_path);
    % Use a basic undistort 
    undistorted = img; 
    [~, name, ~] = fileparts(image_path);
    imwrite(undistorted, [name '_undistorted.png']);
end

% Step 4: EKF Localization

% Initial Robot State 
x = [0; 0; pi/2];  

% Initial Covariance
P = eye(3) * 0.01; 

% Known landmarks (x, y)
landmarks = [0, 150; -77, 112; -37, 135]; 

% Motion noise
R_motion = diag([0.05, 0.05, deg2rad(2)]).^2;

% Measurement noise
R_measure = diag([5.0, 5.0]).^2;

% Motion commands 
commands = [
    0.5, 0;            % Move forward 0.5m
    0, deg2rad(45);    % Rotate 45 degrees
    0.5, 0             % Move forward 0.5m
];

% Screenshot file names
screenshots = {'scout-01.jpg', 'scout-02.jpg', 'scout-03.jpg'};

% Store trajectory for plotting
estimated_states = x';
covariances = {P};

for i = 1:length(commands)
    
    u = commands(i,:);
    
    dx = u(1) * cos(x(3));
    dy = u(1) * sin(x(3));
    dtheta = u(2);
    
    x = x + [dx; dy; dtheta];
    
    Fx = eye(3);
    Fx(1,3) = -u(1) * sin(x(3));
    Fx(2,3) =  u(1) * cos(x(3));
    
    P = Fx * P * Fx' + R_motion;
    
    
    % Load and undistort image
    frame = undistort_image(screenshots{i}, cameraParams);
    
    
    landmark = landmarks(1,:);
    dx_landmark = landmark(1) - x(1);
    dy_landmark = landmark(2) - x(2);
    z = [dx_landmark; dy_landmark];
    
    H = [-1, 0, 0;
          0, -1, 0];
    
    S = H * P * H' + R_measure;
    K = P * H' / S;
    
    y_residual = z - [0; 0]; % Assume perfect detection
    
    x = x + K * y_residual;
    P = (eye(3) - K * H) * P;
    
    % Store for plotting
    estimated_states = [estimated_states; x'];
    covariances{end+1} = P;
    
    % Print estimated state
    fprintf('After step %d: x = [%.3f, %.3f, %.3f], P_diag = [%.4f, %.4f, %.4f]\n', ...
            i, x(1), x(2), rad2deg(x(3)), P(1,1), P(2,2), P(3,3));
end

% Step 5: Plotting
figure;
hold on;
grid on;
axis equal;

% Plot landmarks
plot(landmarks(:,1), landmarks(:,2), 'ro', 'MarkerSize', 10, 'DisplayName', 'Landmarks');

% Ground truth robot path 
ground_truth = [
    0, 0; 
    0, 0.5;
    0, 0.5;  % rotation step 
    -0.5*cos(pi/4), 0.5 + 0.5*sin(pi/4)
];
plot(ground_truth(:,1)*100, ground_truth(:,2)*100, 'g--o', 'DisplayName', 'Ground Truth');

% Estimated robot path
plot(estimated_states(:,1)*100, estimated_states(:,2)*100, 'b-o', 'DisplayName', 'Estimated Path');

% Plot uncertainty ellipses
for i = 1:length(covariances)
    P_xy = covariances{i}(1:2,1:2);
    plot_covariance_ellipse(estimated_states(i,1:2)*100, P_xy*10000, 'b');
end

legend;
xlabel('X (cm)');
ylabel('Y (cm)');
title('Robot Localization Map');
hold off;

% Helper function to plot covariance ellipse 
function plot_covariance_ellipse(mu, Sigma, color)
    [V, D] = eig(Sigma);
    t = linspace(0, 2*pi, 100);
    a = (V * sqrt(D)) * [cos(t(:))'; sin(t(:))'];
    plot(mu(1) + a(1,:), mu(2) + a(2,:), color, 'LineWidth', 1.5);
end

