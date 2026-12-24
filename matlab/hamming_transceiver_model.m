%% =========================================================================
%  Hamming (15,11) Error-Detecting Packet Transceiver - Golden Reference
%  Course : ASIC Design and Automation (Fall 2026) - Ain Shams University
%  Purpose:
%    1. Verify MATLAB built-in encode(..., 15, 11, 'hamming/binary') bit
%       ordering against the RTL specification {DATA[10:0], P[3:0]}.
%    2. Model TX 2-word packet framing & Hamming (15,11) parity generation.
%    3. Model RX header decoding, syndrome checking, and 3-state RX FSM
%       (RX_IDLE, RX_RECEIVE, RX_ERROR).
%    4. Simulate error-free and error-injected cases (1-bit, 2-bit, and
%       payload == header edge case).
%    5. Export cycle-by-cycle golden test vectors for RTL testbench
%       automated verification ($readmemh).
% =========================================================================

clear; clc; close all;

%% 1. Parameters & Constants
N_CODE   = 15;             % Codeword width
K_DATA   = 11;             % Data width
P_BITS   = 4;              % Parity width
HDR_DATA = hex2dec('7EB'); % 11'h7EB Start-of-Frame header

% Built-in MATLAB Hamming(15,11) parity-check matrix H = [I_4 | P]
[H_mat, ~] = hammgen(P_BITS);

%% 2. Bit-Ordering & Parity Equation Verification (Part I Hint)
fprintf('=============================================================\n');
fprintf('  STEP 1: Verifying MATLAB encode() vs. RTL Parity Equations\n');
fprintf('=============================================================\n');

% Inspect known header codeword (11'h7EB)
hdr_cw_matlab = tx_encode_rtl(HDR_DATA);
hdr_cw_hex    = bin2hex_vec(hdr_cw_matlab);
hdr_par_rtl   = rtl_parity_equations(dec2bin_vec(HDR_DATA, K_DATA));

fprintf('Header Data (11-bit)       : 0x%03X  (%s)\n', HDR_DATA, num2str(dec2bin_vec(HDR_DATA, K_DATA), '%d'));
fprintf('MATLAB Parity [P3..P0]     : 0x%X    (%s)\n', bin2dec(num2str(hdr_cw_matlab(12:15), '%d')), num2str(hdr_cw_matlab(12:15), '%d'));
fprintf('RTL Eq Parity [P3..P0]     : 0x%X    (%s)\n', bin2dec(num2str(hdr_par_rtl, '%d')), num2str(hdr_par_rtl, '%d'));
fprintf('Full 15-bit Header Codeword: 0x%04X (%s)\n\n', hex2dec(hdr_cw_hex), num2str(hdr_cw_matlab, '%d'));

% Exhaustive check across all 2^11 = 2048 possible 11-bit data values
mismatches = 0;
for d = 0:(2^K_DATA - 1)
    cw_mat = tx_encode_rtl(d);
    p_rtl  = rtl_parity_equations(dec2bin_vec(d, K_DATA));
    if ~isequal(cw_mat(12:15), p_rtl)
        mismatches = mismatches + 1;
    end
end
fprintf('Exhaustive check (all 2048 values): %d mismatches.\n\n', mismatches);
assert(mismatches == 0, 'ERROR: Bit ordering or parity equation mismatch!');

%% 3. Define Transceiver Test Cases (Part I & Part II Coverage)
% Each test case specifies:
%   name     : Test case description
%   payload  : 11-bit payload data (decimal)
%   hdr_err  : Bit indices [0..14] to flip in Header  ([] = no error)
%   pay_err  : Bit indices [0..14] to flip in Payload ([] = no error)
% Note: Bit 14 is MSB (D10), Bit 0 is LSB (P0), matching RTL [14:0].

test_cases = [
    struct('name', 'Clean Packet 1 (0x5A5)',          'payload', hex2dec('5A5'), 'hdr_err', [],      'pay_err', [])
    struct('name', 'Clean Packet 2 (0x2C3)',          'payload', hex2dec('2C3'), 'hdr_err', [],      'pay_err', [])
    struct('name', 'Clean Packet 3 (All Zeros)',      'payload', hex2dec('000'), 'hdr_err', [],      'pay_err', [])
    struct('name', 'Clean Packet 4 (All Ones)',       'payload', hex2dec('7FF'), 'hdr_err', [],      'pay_err', [])
    struct('name', '1-Bit Error in Header (Data)',    'payload', hex2dec('3AA'), 'hdr_err', [10],    'pay_err', [])
    struct('name', '1-Bit Error in Header (Parity)',  'payload', hex2dec('3AA'), 'hdr_err', [1],     'pay_err', [])
    struct('name', '1-Bit Error in Payload (Data)',   'payload', hex2dec('4D2'), 'hdr_err', [],      'pay_err', [7])
    struct('name', '1-Bit Error in Payload (Parity)', 'payload', hex2dec('4D2'), 'hdr_err', [],      'pay_err', [0])
    struct('name', '2-Bit Error in Header',           'payload', hex2dec('123'), 'hdr_err', [14, 2], 'pay_err', [])
    struct('name', '2-Bit Error in Payload',          'payload', hex2dec('654'), 'hdr_err', [],      'pay_err', [12, 3])
    struct('name', 'Payload == Header (0x7EB)',       'payload', hex2dec('7EB'), 'hdr_err', [],      'pay_err', [])
];

%% 4. Run Cycle-Accurate TX -> Channel -> RX Simulation
fprintf('======================================================================================================\n');
fprintf('  STEP 2: Transceiver Packet Simulation Results\n');
fprintf('======================================================================================================\n');
fprintf('%-32s | %-6s | %-6s | %-6s | %-6s | %-11s | %-11s\n', ...
    'Test Case', 'TX_HDR', 'RX_HDR', 'TX_PAY', 'RX_PAY', 'HDR_Status', 'PAY_Status');
fprintf('------------------------------------------------------------------------------------------------------\n');

% Store cycle-by-cycle vectors for Verilog testbench export
% Columns: [rx_link_in_15b, exp_rx_valid, exp_rx_error, exp_rx_data_11b]
vec_log = [];

% Start with 1 IDLE cycle
rx_state = 'RX_IDLE';
[rx_state, v, e, d_out] = rx_fsm_step(rx_state, zeros(1, N_CODE), H_mat, HDR_DATA);
vec_log = [vec_log; 0, v, e, d_out];

for tc = 1:length(test_cases)
    t = test_cases(tc);

    % --- TX Framing: Word 0 (Header) & Word 1 (Payload) ---
    tx_hdr = tx_encode_rtl(HDR_DATA);
    tx_pay = tx_encode_rtl(t.payload);

    % --- Channel Error Injection ---
    rx_hdr = inject_errors(tx_hdr, t.hdr_err);
    rx_pay = inject_errors(tx_pay, t.pay_err);

    % --- RX Cycle 0: Process Header Word ---
    [rx_state, v_hdr, e_hdr, d_hdr] = rx_fsm_step(rx_state, rx_hdr, H_mat, HDR_DATA);
    vec_log = [vec_log; bin_vec2dec(rx_hdr), v_hdr, e_hdr, d_hdr];

    % --- RX Cycle 1: Process Payload Word ---
    [rx_state, v_pay, e_pay, d_pay] = rx_fsm_step(rx_state, rx_pay, H_mat, HDR_DATA);
    vec_log = [vec_log; bin_vec2dec(rx_pay), v_pay, e_pay, d_pay];

    % --- Insert 1 IDLE Cycle Between Packets ---
    [rx_state, v_idl, e_idl, d_idl] = rx_fsm_step(rx_state, zeros(1, N_CODE), H_mat, HDR_DATA);
    vec_log = [vec_log; 0, v_idl, e_idl, d_idl];

    % --- Format Status Strings ---
    if v_hdr, hdr_str = 'VALID'; elseif e_hdr, hdr_str = 'ERROR'; else, hdr_str = 'IDLE'; end
    if v_pay
        pay_str = sprintf('VALID(0x%03X)', d_pay);
    elseif e_pay
        pay_str = 'ERROR';
    else
        pay_str = 'SKIPPED';
    end

    fprintf('%-32s | 0x%04X | 0x%04X | 0x%04X | 0x%04X | %-11s | %-11s\n', ...
        t.name, bin_vec2dec(tx_hdr), bin_vec2dec(rx_hdr), ...
        bin_vec2dec(tx_pay), bin_vec2dec(rx_pay), hdr_str, pay_str);
end
fprintf('======================================================================================================\n\n');

%% 5. Export Golden Vectors for SystemVerilog Testbench ($readmemh)
% Format per line (hex): <rx_link_in(4 hex)> <exp_valid(1)> <exp_error(1)> <exp_rx_data(3 hex)>
out_file = 'golden_vectors.txt';
fid = fopen(out_file, 'w');
for tc = 1:length(test_cases)
    t = test_cases(tc);

    % Build 15-bit error masks from bit positions [0..14]
    hdr_mask = sum(bitset(0, t.hdr_err + 1));
    pay_mask = sum(bitset(0, t.pay_err + 1));

    % Encode payload codeword
    tx_pay_cw = bin_vec2dec(tx_encode_rtl(t.payload));

    % Expected flags matching tb_top's 3-state RX behavior
    hdr_err_flag   = ~isempty(t.hdr_err);
    pay_err_flag   = (~hdr_err_flag) && (~isempty(t.pay_err));
    pay_valid_flag = (~hdr_err_flag) && isempty(t.pay_err);

    % 7 columns: data(hex) hdr_mask(hex) pay_mask(hex) pay_cw(hex) hdr_err(bin) pay_valid(bin) pay_err(bin)
    fprintf(fid, '%03X %04X %04X %04X %d %d %d\n', ...
        t.payload, hdr_mask, pay_mask, tx_pay_cw, ...
        hdr_err_flag, pay_valid_flag, pay_err_flag);
end
fclose(fid);

%% =========================================================================
%  LOCAL HELPER FUNCTIONS
% =========================================================================

function cw_rtl = tx_encode_rtl(data_dec)
% Encodes an 11-bit integer using MATLAB's built-in Hamming(15,11) encoder
% and reorders the output to match RTL format: {DATA[10:0], P[3:0]}.
%
% MATLAB encode(msg, 15, 11, 'hamming/binary') outputs [P(3..0), D(10..0)]
% when msg is supplied MSB-first [D(10), D(9), ..., D(0)].
    msg_msb_first = dec2bin_vec(data_dec, 11);
    cw_matlab     = encode(msg_msb_first, 15, 11, 'hamming/binary');
    cw_rtl        = [cw_matlab(5:15), cw_matlab(1:4)];
end

function p = rtl_parity_equations(data_msb_first)
% Computes parity directly from the project specification XOR equations
% for independent verification against MATLAB's built-in encode().
    D = fliplr(data_msb_first); % D(1) = D[0] (LSB), ..., D(11) = D[10] (MSB)
    p3 = mod(D(1) + D(2) + D(3) + D(5) + D(7) + D(8)  + D(11), 2);
    p2 = mod(D(3) + D(4) + D(5) + D(6) + D(8) + D(10) + D(11), 2);
    p1 = mod(D(2) + D(3) + D(4) + D(5) + D(7) + D(9)  + D(10), 2);
    p0 = mod(D(1) + D(2) + D(3) + D(4) + D(6) + D(8)  + D(9),  2);
    p  = [p3, p2, p1, p0];
end

function [syn, syn_ok] = rx_syndrome_check(cw_rtl, H_mat)
% Computes 4-bit syndrome using MATLAB's H matrix from hammgen(4).
% Reorders RTL {DATA[10:0], P[3:0]} back to MATLAB's [P[3:0], DATA[10:0]].
    cw_matlab = [cw_rtl(12:15), cw_rtl(1:11)];
    syn       = mod(cw_matlab * H_mat', 2);
    syn_ok    = all(syn == 0);
end

function [next_state, rx_valid, rx_error, rx_data] = rx_fsm_step(state, rx_link, H_mat, hdr_const)
% Cycle-accurate behavioral model matching rx_fsm.sv + rx_checker.sv:
%   - RX_IDLE   : Checks for non-zero header match + zero syndrome.
%                 Valid header -> RX_RECEIVE; invalid -> RX_ERROR (skip 1 word).
%   - RX_RECEIVE: Evaluates payload syndrome, outputs data/valid or error,
%                 then returns unconditionally to RX_IDLE.
%   - RX_ERROR  : Absorbs orphaned payload cycle after a bad header -> RX_IDLE.
    rx_valid = 0;
    rx_error = 0;
    rx_data  = 0;

    [~, syn_ok] = rx_syndrome_check(rx_link, H_mat);
    is_idle     = all(rx_link == 0);
    rx_upper11  = bin_vec2dec(rx_link(1:11));
    hdr_ok      = (~is_idle) && (rx_upper11 == hdr_const) && syn_ok;
    hdr_err     = (~is_idle) && (~hdr_ok);

    switch state
        case 'RX_IDLE'
            if is_idle
                next_state = 'RX_IDLE';
            elseif hdr_ok
                rx_valid   = 1;
                next_state = 'RX_RECEIVE';
            elseif hdr_err
                rx_error   = 1;
                next_state = 'RX_ERROR';
            else
                next_state = 'RX_IDLE';
            end

        case 'RX_RECEIVE'
            if syn_ok
                rx_valid = 1;
                rx_data  = rx_upper11;
            else
                rx_error = 1;
            end
            next_state = 'RX_IDLE';

        case 'RX_ERROR'
            % Skip the orphaned payload word cleanly
            next_state = 'RX_IDLE';

        otherwise
            next_state = 'RX_IDLE';
    end
end

function cw_corrupt = inject_errors(cw_rtl, bit_positions)
% Flips bits at RTL indices [0..14], where 14 = MSB (D10) and 0 = LSB (P0).
    cw_corrupt = cw_rtl;
    for k = 1:length(bit_positions)
        idx = 15 - bit_positions(k); % Convert RTL index to MATLAB 1-based index
        cw_corrupt(idx) = xor(cw_corrupt(idx), 1);
    end
end

function vec = dec2bin_vec(val, width)
    vec = double(dec2bin(val, width) - '0');
end

function val = bin_vec2dec(vec)
    val = bin2dec(char(vec + '0'));
end

function hex_str = bin2hex_vec(vec)
    hex_str = dec2hex(bin_vec2dec(vec), 4);
end