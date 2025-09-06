#!/usr/bin/python3
from PIL import Image
import numpy as np
import sys


def hex_to_image(hex_file, output_image, size=(128, 128)):
    with open(hex_file, 'r') as f:
        lines = f.readlines()
    data = [int(line.strip(), 16) for line in lines]
    img = np.array(data, dtype=np.uint8).reshape(size)
    Image.fromarray(img).save(output_image)

if __name__ == "__main__":
    hex_to_image(sys.argv[1], sys.argv[2])
