# Use the official Python 3.12 image as a base
# Using 'slim' for a smaller image size
FROM python:3.12-slim

# Install system dependencies needed for audio processing
# ffmpeg is essential for libraries like pydub and torchaudio
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*

# Set the working directory inside the container
WORKDIR /app

# Copy the requirements file into the container
COPY requirements.txt .

# Install Python dependencies from the requirements file
# --no-cache-dir reduces image size by not storing the cache
RUN pip install --no-cache-dir -r requirements.txt

# Lightweight way of dealing with cv2 dependencies
# This avoids installing many large apt packages by using the headless version
RUN pip uninstall -y opencv-python
RUN pip install opencv-python-headless

# Create appuser with a home directory
# Using a high UID (1000) to avoid conflicts with system users
RUN useradd -m -u 1000 -s /bin/bash appuser

# Create and set permissions for cache/config directories
# This allows you to pip install packages on-the-fly inside the
# running container as a non-root user without permission errors.
RUN mkdir -p /.cache && chmod 777 /.cache
RUN mkdir -p /.local && chmod 777 /.local
RUN mkdir -p /.config && chmod 777 /.config

# Give appuser ownership of the /app directory and all files in it
RUN chown -R appuser:appuser /app

# Switch to appuser for running the container
USER appuser

# This sets the default command for the container.
# When you run 'docker compose run', it will drop you into a bash shell.
CMD ["bash"]