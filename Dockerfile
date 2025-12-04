# ----------------------------------------------------------------------
# STAGE 1: Builder Stage (To install dependencies efficiently)
# ----------------------------------------------------------------------
# FROM: Specifies the base image. We use a Python 3.12 image with a slim
# variant for a smaller starting size, and name this stage 'builder'.
FROM python:3.12-slim AS builder

# WORKDIR: Sets the working directory inside the container for all subsequent
# commands (like COPY and RUN).
WORKDIR /app

# COPY: Copy the local requirements.txt file into the /app directory in the image.
COPY requirements.txt .

# RUN: Executes the command to install all Python dependencies from the
# requirements.txt file.
# --no-cache-dir reduces the image size by not storing cache files.
RUN pip install --no-cache-dir -r requirements.txt

# ----------------------------------------------------------------------
# STAGE 2: Production/Runtime Stage (The final, minimal image)
# ----------------------------------------------------------------------
# FROM: Start a new, fresh image based on the same minimal Python base.
FROM python:3.12-slim

# ENV: Set environment variables that improve Python's performance and output:
# PYTHONDONTWRITEBYTECODE: Prevents Python from writing .pyc files (saves space).
# PYTHONUNBUFFERED: Ensures Python output is immediately written to stdout/stderr.
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# WORKDIR: Set the working directory for this final stage.
WORKDIR /app

# COPY --from=builder: The magic of multi-stage builds. We copy the installed
# dependencies (site-packages) only, from the 'builder' stage into this stage.
COPY --from=builder /usr/local/lib/python3.12/site-packages /usr/local/lib/python3.12/site-packages
COPY --from=builder /usr/local/bin/ /usr/local/bin/

# COPY: Copy the actual Django project source code from your local machine ('.')
# into the container's working directory ('/app').
COPY . /app

# EXPOSE: Informs Docker that the container will listen on the specified port.
# This is documentation; it doesn't actually publish the port unless you use -p flag.
EXPOSE 8000

# CMD: The final command to run when the container starts.
# We use Gunicorn, a production-grade Python WSGI HTTP Server.
# --bind 0.0.0.0:8000: Binds the server to all network interfaces on port 8000.
# ci_project.wsgi: Specifies the entry point to your Django application's WSGI file.
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "ci_project.wsgi"]