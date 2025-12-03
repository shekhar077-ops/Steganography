clear all;
close all;

% Specify the image you want directly
filepath = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_tian_DE/New Gray/018.jpg';
[~, filename, ext] = fileparts(filepath);
filename = [filename, ext];

output_csv = 'embedding_results_2.csv';
output_folder = 'Watermarked_Images_2/';
mkdir(output_folder);


fprintf('Processing single image: %s\n', filename);
ORIGINAL_IMAGE = imread(filepath);

% CSV header
fid = fopen(output_csv, 'w');
fprintf(fid, 'MessageIndex,ImageName,PayloadBits,InitialPSNR,FinalPSNR,HammingDistance\n');

num_messages = 100;
payload_length = 512;  % You can increase this if needed

for msg_idx = 1:num_messages
    fprintf('Embedding message %d\n', msg_idx);
    PAYLOAD = randi([0 1], 1, payload_length);

    try
        % Embed
        [WATERMARKED_IMAGE] = DE_Encode(ORIGINAL_IMAGE, PAYLOAD);

        % Initial PSNR
        [PSNR_OUT, ~] = psnr(ORIGINAL_IMAGE, WATERMARKED_IMAGE);

        % Decode
        try
            [WATERMARK_PAYLOAD, ORG_IMAGE] = DE_Decode(WATERMARKED_IMAGE);
        catch
            fprintf('Decoding failed for message %d. Skipping.\n', msg_idx);
            continue;
        end

        % Final PSNR
        [PSNR_OUT_final, ~] = psnr(ORIGINAL_IMAGE, ORG_IMAGE);

        % Hamming Distance
        g = getHammingDistance(PAYLOAD, WATERMARK_PAYLOAD);

        % Save only if decoding worked and PSNR2 is Inf
        if isinf(PSNR_OUT_final)
            out_img_path = fullfile(output_folder, sprintf('WM_%d_%s', msg_idx, filename));
            imwrite(uint8(WATERMARKED_IMAGE), out_img_path, 'tif');

            % Write to CSV
           payload_str = num2str(PAYLOAD);       % Convert [1 0 1 ...] to '1 0 1 ...'
payload_str = regexprep(payload_str, ' ', '');  % Remove spaces to get '101...'

fprintf(fid, '%d,%s,%d,%.4f,%.4f,%d,%s\n', msg_idx, filename, length(PAYLOAD), PSNR_OUT, PSNR_OUT_final, g, payload_str);

        else
            fprintf('PSNR2 not Inf for message %d. Skipping saving.\n', msg_idx);
        end

    catch ME
        fprintf('Error processing message %d: %s\n', msg_idx, ME.message);
        continue;
    end
end

fclose(fid);
fprintf('Finished embedding 100 messages in image: %s\n', filename);
