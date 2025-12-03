I = imread("000.jpg");
I=im2gray(I);
fixed_message = 'This is a secret watermark message for testing.'; 
bin_msg = dec2bin(fixed_message, 8)';
bin_msg = bin_msg(:)' - '0';  % Convert to binary array
msg_len = length(bin_msg);
I1=I;
I = double(I);
[m, n] = size(I);
block_size = 4;
blocks = mat2cell(I, repmat(block_size, 1, m/block_size), repmat(block_size, 1, n/block_size));
 max_bits = numel(blocks); % One bit per block
    embed_len = min(msg_len, max_bits);
    excess_bits = bin_msg(embed_len+1:end);
    embed_msg = bin_msg(1:embed_len);
 % Step 2: Embed message bits into SVs of each block
    new_blocks = blocks;
    for i = 1:embed_len
        B = blocks{i};
        [U, S, V] = svd(B);
        s = diag(S);
        
        % Embed the bit using the algorithm
        d_k = 20; % fixed quant step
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

    % Reconstruct the image
    W = cell2mat(new_blocks);
    W = uint8(W);

       % --- Decode ---
    %extracted_bits = zeros(1, embed_len);
    for i = 1:embed_len
        B = new_blocks{i};
        [~, S, ~] = svd(B);
        s = diag(S);
        v = s;
        norm_v = norm(v) + 1;
        S_val = round(norm_v / d_k);
        t = mod(S_val, 2);
        if t == 0
    extracted_bits(i) = 0;
else
    extracted_bits(i) = 1;
end

    end
    
    % Convert to characters
    bits_to_convert = extracted_bits(1:floor(length(extracted_bits)/8)*8);
    chars = char(bin2dec(reshape(char(bits_to_convert+'0'), 8, []).'))';