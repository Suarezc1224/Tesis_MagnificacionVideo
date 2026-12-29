function gain = testAccelerationSign()
% The correction added to the original phase must reinforce a target tone.
    pairs = [10 30; 4.5 30; 7 30; 10.2 50];
    gain = zeros(size(pairs,1),1);
    op = vmmHandheldOperators();
    for i = 1:size(pairs,1)
        f = pairs(i,1); fs = pairs(i,2);
        k = vmmGaussianDerivativeKernel(f,fs,2);
        r = (numel(k)-1)/2;
        H = sum(double(k).*exp(2i*pi*f*(-r:r)/fs));
        t = (0:299)'/fs;
        q = single(reshape(cos(2*pi*f*t+.37),1,1,[]));
        [a,w] = vmmJerkAwareWeight(q,fs,f,1);
        ix = r+1:numel(t)-r;
        x = double(q(ix)); y = double(a(ix));
        gain(i) = dot(x,y)/dot(x,x);
        fprintf('f=%g Hz, fs=%g Hz, H=%+.8f, gain=%+.8f\n',f,fs,real(H),gain(i));
        assert(abs(imag(H))<1e-6 && abs(real(H)-gain(i))<1e-5);
        assert(all(isfinite(w) & w>=0 & w<=1,'all'));
        assert(max(abs(y-gain(i)*x))<1e-5);
        dc = vmmJerkAwareWeight(ones(size(q),'single'),fs,f,1);
        assert(max(abs(dc(:)))<1e-5);
        d = op.dictionary(t,f);
        rec = op.recover(q,true,d,3,.05);
        assert(max(abs(rec(:)-q(:)))<1e-5);
    end
    assert(all(abs(gain-1)<1e-5),'PVM:PhaseSign', ...
        'Expected unit positive gain for additive phase magnification.');
end
