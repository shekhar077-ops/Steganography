% fixed message multiple images with verification
clear all;
close all;
clc;

% === Full paths ===
inputFolder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/New Gray';
outputFolder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/Set2'; 
capacityLogFile = 'capacity_log.csv';

imageFiles = dir(fullfile(inputFolder, '*.jpg'));  % Adjust for .jpg/.bmp etc.
fid = fopen(capacityLogFile, 'w');

fprintf(fid, 'ImageName\tTotalCapacity\tEmbeddedLength\tPSNR(dB)\tMatch\n');  % Header

for k = 1:length(imageFiles)
    imageName = imageFiles(k).name;
    inputPath = fullfile(inputFolder, imageName);
    ORIGINAL_IMAGE = imread(inputPath);
    
    if size(ORIGINAL_IMAGE, 3) == 3
        ORIGINAL_IMAGE = rgb2gray(ORIGINAL_IMAGE);  % Ensure grayscale
    end

    % Call DE_Encode once to get capacity
    dummyMessage = zeros(1, 1);  % Dummy message
    [~, MAX_WATERMARK_LENGTH] = DE_Encode(ORIGINAL_IMAGE, dummyMessage);  % Ensure DE_Encode returns totalCapacity

    if MAX_WATERMARK_LENGTH < 1
        fprintf('Skipping %s: Insufficient capacity\n', imageName);
        continue;
    end

    fixedMessageLength = (MAX_WATERMARK_LENGTH-300);  % Estimated overhead
    if fixedMessageLength <= 0
        fprintf('Skipping %s: Too small for message\n', imageName);
        continue;
    end

    % Generate watermark message
    WATERMARK_msg = randi([0 1], 1, 512);

    % Embed watermark
    WATERMARKED_IMAGE = DE_Encode(ORIGINAL_IMAGE, WATERMARK_msg);

    if isempty(WATERMARKED_IMAGE)
        fprintf('Embedding failed for %s\n', imageName);
        continue;
    end

    % Decode watermark
    try
        [RECOVERED_IMAGE, EXTRACTED_MESSAGE] = DE_Decode(WATERMARKED_IMAGE);
        % Compare messages
        isMatch = isequal(WATERMARK_msg, EXTRACTED_MESSAGE);
    catch decodeError
        warning('Decoding failed for %s: %s\n', imageName, decodeError.message);
        isMatch = false;
    end

    % Calculate PSNR
    psnrValue = psnr(uint8(WATERMARKED_IMAGE), uint8(ORIGINAL_IMAGE));
    psnrValue2 = psnr(uint8(RECOVERED_IMAGE), uint8(ORIGINAL_IMAGE));

    % Save watermarked image
    outputPath = fullfile(outputFolder, imageName);
    imwrite(uint8(WATERMARKED_IMAGE), outputPath);

if isMatch
    % Save only if match is true
    imwrite(uint8(WATERMARKED_IMAGE), outputPath);
    fprintf(fid, '%s\t%d\t%d\t%.2f\t%.2f\t%s\n', imageName, totalPayload, fixedMessageLength, psnrValue, psnrValue2, string(isMatch));
    fprintf('Processed %s | Capacity: %d | Message: %d bits | PSNR: %.2f dB | Match: %s\n', ...
        imageName, totalPayload, fixedMessageLength, psnrValue, string(isMatch));
else
    fprintf('Skipping save: verification failed for %s\n', imageName);
end
   
end

fclose(fid);
