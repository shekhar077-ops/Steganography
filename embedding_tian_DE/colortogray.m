% Define folders
inputFolder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/OriginalImages';   % Replace with your folder
outputFolder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/New Gray'; % Replace with your folder

% Create output folder if it doesn't exist
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

% Get list of image files
imageFiles = dir(fullfile(inputFolder, '*.*'));
validExtensions = {'.jpg', '.jpeg', '.png', '.bmp', '.tif', '.tiff'};

for k = 1:length(imageFiles)
    [~, ~, ext] = fileparts(imageFiles(k).name);
    if ~ismember(lower(ext), validExtensions)
        continue;  % Skip non-image files
    end

    % Read image
    imgPath = fullfile(inputFolder, imageFiles(k).name);
    img = imread(imgPath);

    % Convert to grayscale if not already
    if size(img, 3) == 3
        grayImg = rgb2gray(img);
    else
        grayImg = img;  % Already grayscale
    end

    % Save grayscale image to output folder
    outputPath = fullfile(outputFolder, imageFiles(k).name);
    imwrite(grayImg, outputPath);

    fprintf('Processed and saved: %s\n', imageFiles(k).name);
end
