%% WCDMA downlink, two cells, WITH scrambling code
% Same setup as wcdma_without_scrambling.m, but each cell multiplies its
% signal by its own PN scrambling code (S1 for cell 1, S2 for cell 2),
% generated from two 9th-order LFSR polynomials.
%   g1(z) = z^9 + z^7 + z^2 + 1        init [1 0 1 1 0 0 0 1 0]
%   g2(z) = z^9 + z^6 + z^5 + z^2 + 1  init [0 1 0 1 1 0 1 0 0]
% Expected result: average BER ~ 0.03 (down from ~0.25)

clear all;
close all;
clc;
%% Constants
codeLength=8;
dataLength=100000;
%% Initializations
wcode=comm.WalshCode;
wcode.Length=codeLength;
wcode.SamplesPerFrame=dataLength*codeLength;
pncode1=comm.PNSequence;
pncode1.Polynomial=[9 7 2 0];
pncode1.InitialConditions=[1 0 1 1 0 0 0 1 0];
pncode1.SamplesPerFrame=wcode.SamplesPerFrame;
pncode2=comm.PNSequence;
pncode2.Polynomial=[9 6 5 2 0];
pncode2.InitialConditions=[0 1 0 1 1 0 1 0 0];
pncode2.SamplesPerFrame=wcode.SamplesPerFrame;
err=comm.ErrorRate;
%% generate data
d11=randi([0,1],1,dataLength);
d12=randi([0,1],1,dataLength);
d21=randi([0,1],1,dataLength);
d22=randi([0,1],1,dataLength);
wcode.Index=2;
c1=wcode.step()';
release(wcode);
wcode.Index=4;
c2=wcode.step()';
release(wcode);
s1=pncode1.step()';
s2=pncode2.step()';
s1=2*s1-1;
s2=2*s2-1;
%% Transmit
%Unipolar NRZ to Polar NRZ
d11_p=2*d11-1;
d12_p=2*d12-1;
d21_p=2*d21-1;
d22_p=2*d22-1;
%extending&spreading
d11_s=kron(d11_p,ones(1,codeLength));
y11=c1.*d11_s;
d12_s=kron(d12_p,ones(1,codeLength));
y12=c2.*d12_s;
d21_s=kron(d21_p,ones(1,codeLength));
y21=c1.*d21_s;
d22_s=kron(d22_p,ones(1,codeLength));
y22=c2.*d22_s;
cell1_tx=(y11+y12).*s1;
cell2_tx=(y21+y22).*s2;
%% Receive
cell1_rx=cell1_tx+cell2_tx;
cell2_rx=cell2_tx+cell1_tx;
%despread
z11=cell1_rx.*s1.*c1;
z12=cell1_rx.*s1.*c2;
z21=cell2_rx.*s2.*c1;
z22=cell2_rx.*s2.*c2;
%integration
t11=reshape(z11,codeLength,dataLength);
t11=mean(t11);
t12=reshape(z12,codeLength,dataLength);
t12=mean(t12);
t21=reshape(z21,codeLength,dataLength);
t21=mean(t21);
t22=reshape(z22,codeLength,dataLength);
t22=mean(t22);
%decision making
d11_r=double(t11>0);
d12_r=double(t12>0);
d21_r=double(t21>0);
d22_r=double(t22>0);
d11_rp=2*d11_r-1;
d12_rp=2*d12_r-1;
d21_rp=2*d21_r-1;
d22_rp=2*d22_r-1;
%% BER calculation
result11=err.step(d11',d11_r');
reset(err);
result12=err.step(d12',d12_r');
reset(err);
result21=err.step(d21',d21_r');
reset(err);
result22=err.step(d22',d22_r');
reset(err);
ber=[result11(1) result12(1) result21(1) result22(1)];
average_BER=sum(ber)/length(ber);
display(average_BER);
