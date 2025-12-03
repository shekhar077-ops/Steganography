import os
import shutil

# Paths
source_image_path = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_SVD/Test folder_gray/380.jpg'  # Change to your source image path
destination_folder = 'C:/Users/KIIT/Desktop/Project_bbau/embedding_SVD/New_Gray_2_1000'

# Create destination folder if it doesn't exist
os.makedirs(destination_folder, exist_ok=True)

# Duplicate the image 1000 times
for i in range(1, 11):
    new_name = f'image_{i}.jpg'  # You can change the prefix as needed
    new_path = os.path.join(destination_folder, new_name)
    shutil.copy(source_image_path, new_path)

print(f"✅ Duplicated 1000 images into: {destination_folder}")
