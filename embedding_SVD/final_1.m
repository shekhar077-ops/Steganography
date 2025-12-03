clc; clear; close all;

input_folder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_SVD/Test folder_gray';
output_folder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_SVD/OUT_test_11';

summary = {};
files = dir(fullfile(input_folder, '*.jpg'));
saved_count = 0;  % Counter for saved images

for idx = 1:length(files)
    if saved_count == 1000
        break;
    end

    filename = files(idx).name;
    img_path = fullfile(input_folder, filename);
    I = imread(img_path);
    I = im2gray(I);

    fixed_message = ['Space exploration is a pursuit that inspires curiosity and drives technological advancement across the globe. ' ...
        'From the early days of rocketry to modern missions to Mars, the journey beyond Earth has fascinated humanity. ' ...
        'Telescopes reveal galaxies far away, and satellites help monitor Earth''s changing climate. ' ...
        'In the past decade, private companies have joined the effort, aiming to make space travel more accessible. ' ...
        'Scientists continue to study planets, stars, and cosmic phenomena to unlock the secrets of the universe. ' ...
        'Astronauts train for years to live and work in the harsh environment of space. ' ...
        'International space agencies collaborate on large-scale missions, sharing data and innovation. ' ...
        'The future may include colonies on the Moon or even Mars, where sustainable life support is key. ' ...
        'Technologies developed for space often improve life on Earth. ' ...
        'As we reach for the stars, we learn more about ourselves and our planet. ' ...
        'The dream of exploring space continues to unite and inspire generations to come.'];

    bin_msg = dec2bin(fixed_message, 8)';
    bin_msg = bin_msg(:)' - '0';
    msg_len = length(bin_msg);
    I1 = I;
    I = double(I);
    [m, n] = size(I);
    block_size = 4;
    blocks = mat2cell(I, repmat(block_size, 1, m/block_size), repmat(block_size, 1, n/block_size));
    max_bits = numel(blocks);
    embed_len = min(msg_len, max_bits);
    embed_msg = bin_msg(1:embed_len);

    new_blocks = blocks;
    for i = 1:embed_len
        B = blocks{i};
        [U, S, V] = svd(B);
        s = diag(S);

        d_k = 20;
        v = s;
        norm_v = norm(v) + 1;
        S_val = floor(norm_v / d_k);

        if embed_msg(i) == 1
            if mod(S_val, 2) == 0
                S_val = S_val + 1;
            end
        else
            if mod(S_val, 2) == 1
                S_val = S_val + 1;
            end
        end

        n_prime = d_k * S_val;
        v_mod = (v / norm_v) * n_prime;
        S_new = diag(v_mod);

        new_blocks{i} = U * S_new * V';
    end

    W = cell2mat(new_blocks);
    W = uint8(W);

    % --- Decode ---
    extracted_bits = zeros(1, embed_len);
    for i = 1:embed_len
        B = new_blocks{i};
        [~, S, ~] = svd(B);
        s = diag(S);
        v = s;
        norm_v = norm(v) + 1;
        S_val = round(norm_v / d_k);
        t = mod(S_val, 2);
        extracted_bits(i) = t;
    end

    bits_to_convert = extracted_bits(1:round(length(extracted_bits)/8)*8);
    chars = char(bin2dec(reshape(char(bits_to_convert + '0'), 8, []).'))';

    psnr_out = psnr(I1, W);
    ham_dis = hamming_distance(embed_msg, extracted_bits);
    excess = stringDifference(fixed_message, chars);

    % Only save if hamming distance is zero
    if ham_dis == 0
        out_path = fullfile(output_folder, filename);
        imwrite(W, out_path);

        saved_count = saved_count + 1;
        summary{end+1, 1} = filename;
        summary{end, 2} = char(fixed_message);
        summary{end, 3} = char(chars);
        summary{end, 4} = ham_dis;
        summary{end, 5} = psnr_out;
        summary{end, 6} = char(excess);

        fprintf('Saved %d: %s (Hamming distance: 0)\n', saved_count, filename);
    end
end

% Save summary CSV
summary_table = cell2table(summary, 'VariableNames', ...
    {'Image', 'EmbeddedMessage', 'ExtractedMessage', 'HammingDistance', 'psnrOrgVsMarkd', 'Excess_msg'});
disp(summary_table(1,:))
writetable(summary_table, 'watermark_results_1_test.csv');
