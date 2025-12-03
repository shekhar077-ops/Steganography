clear all;
close all;

image_folder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/New Gray/';
output_csv = 'embedding_results.csv';
output_folder = 'Watermarked_Images/';
mkdir(output_folder);

% Payload
PAYLOAD = randi([0 1], 1, 512);  % Can be adjusted

% CSV header
fid = fopen(output_csv, 'w');
fprintf(fid, 'ImageName,PayloadBits,InitialPSNR,FinalPSNR,HammingDistance\n');

% List of images
image_files = dir(fullfile(image_folder, '*.jpg'));

for i = 1:length(image_files)
    try
        filename = image_files(i).name;
        filepath = fullfile(image_folder, filename);
        fprintf('Processing: %s\n', filename);
        
        ORIGINAL_IMAGE = imread(filepath);
        
        % Embed
        [WATERMARKED_IMAGE] = DE_Encode(ORIGINAL_IMAGE, PAYLOAD);
        
        % Initial PSNR
        [PSNR_OUT, ~] = psnr(ORIGINAL_IMAGE, WATERMARKED_IMAGE);
        
        % Decode
        try
            [WATERMARK_PAYLOAD, ORG_IMAGE] = DE_Decode(WATERMARKED_IMAGE);
        catch
            fprintf('Decoding failed for %s. Skipping.\n', filename);
            continue;
        end

        % Final PSNR
        [PSNR_OUT_final, ~] = psnr(ORIGINAL_IMAGE, ORG_IMAGE);
        
        % Hamming Distance
        g = getHammingDistance(PAYLOAD, WATERMARK_PAYLOAD);

        % Check condition: save only if PSNR2 is Inf and decoding worked
        if isinf(PSNR_OUT_final)
            % Save watermarked image
            out_img_path = fullfile(output_folder, ['WM_' filename]);
            imwrite(uint8(WATERMARKED_IMAGE), out_img_path, 'tif');
            
            % Write to CSV
            fprintf(fid, '%s,%d,%.4f,%.4f,%d\n', filename, length(PAYLOAD), PSNR_OUT, PSNR_OUT_final, g);
        else
            fprintf('PSNR2 not Inf for %s. Skipping saving.\n', filename);
        end
    catch ME
        fprintf('Error processing %s: %s\n', filename, ME.message);
        continue;
    end
end

fclose(fid);
fprintf('Processing completed.\n');
