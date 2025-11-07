# --- Stage 1: The "Builder" Stage ---
# We use an alpine image as it's very small.
# We'll install uv here, create the environment, and then discard this stage.
FROM python:3.11-alpine AS builder

# Install uv using pip
RUN pip install uv

# Set the working directory
WORKDIR /app

# Copy the pyproject.toml file
# We copy this first to take advantage of Docker's layer caching.
COPY pyproject.toml .

# Create the virtual environment, activate it, and sync dependencies
# all in a single RUN command to ensure we're in the same shell session.
RUN uv venv /opt/venv && \
    . /opt/venv/bin/activate && \
    uv pip sync pyproject.toml

# Copy your actual Python script
COPY main.py .

# --- Stage 2: The "Final" Image ---
# This is the image you will actually use. We start from a clean
# alpine base, which is tiny.
FROM python:3.11-alpine

# Set the working directory
WORKDIR /app

# Copy *only* the virtual environment from the builder stage
COPY --from=builder /opt/venv /opt/venv

# Copy *only* the Python script from the builder stage
COPY --from=builder /app/main.py .

# Add the virtual environment's bin directory to the system PATH.
# This ensures that when we run "python", it uses the one from our venv.
ENV PATH="/opt/venv/bin:$PATH"

# Set the default command to run when the container starts
CMD ["python", "main.py"]