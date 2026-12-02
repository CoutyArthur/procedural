import numpy as np
import matplotlib.pyplot as plt
import cv2
from scipy.stats import norm

img = cv2.imread("granitTest.png",cv2.IMREAD_GRAYSCALE)


mean = np.mean(img)
var = np.var(img)
fig,ax = plt.subplots(1,4)
ax[0].imshow(img, cmap="gray")
ax[1].hist(img.ravel(), bins=256, range=(0,256), density = True)

x = np.linspace(0,256, 100)
ax[1].plot(x, norm.pdf(x,  mean, np.sqrt(var)))

fourrier = np.fft.fft2(img)
fourrierShift = np.fft.fftshift(fourrier)
magnitude = np.log1p(np.abs(fourrierShift))
phase = np.angle(fourrierShift)
ax[2].imshow(magnitude)
ax[3].imshow(phase)

plt.show()

