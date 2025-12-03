import numpy as np

# Load the .npy file
kernels = np.load('C:/Users/KIIT/Downloads/Deep-Steganalysis-main/models/SRM_Kernels.npy', allow_pickle=True)

# Print the shape and type
print("Shape:", kernels.shape)
print("Data type:", type(kernels))
print("First kernel:\n", kernels[0])
