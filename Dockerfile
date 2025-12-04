FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# ---------------------------------------------------------
# 1. Install system dependencies as root
# ---------------------------------------------------------
RUN apt-get update && \
    apt-get install -y wget apt-transport-https software-properties-common && \
    apt-get install -y python3 python3-venv python3-pip && \
    apt-get clean

# ---------------------------------------------------------
# 2. Install PowerShell (pwsh)
# ---------------------------------------------------------
RUN wget https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb && \
    dpkg -i packages-microsoft-prod.deb && \
    apt-get update && \
    apt-get install -y powershell && \
    rm packages-microsoft-prod.deb

# ---------------------------------------------------------
# 3. Create non-root user
# ---------------------------------------------------------
RUN useradd -m -s /bin/bash appuser

# Create app directory and grant ownership
RUN mkdir -p /app && chown -R appuser:appuser /app

# ---------------------------------------------------------
# 4. Switch to non-root user
# ---------------------------------------------------------
USER appuser
WORKDIR /app

# ---------------------------------------------------------
# 5. Copy project files and install Python deps
# ---------------------------------------------------------
COPY --chown=appuser:appuser . /app

# create virtual environment
RUN python3 -m venv /app/.venv

# install requirements in venv
RUN /app/.venv/bin/pip install --upgrade pip && \
    /app/.venv/bin/pip install -r /app/requirements.txt

# ---------------------------------------------------------
# 6. Runtime settings
# ---------------------------------------------------------
ENV PORT=8000
EXPOSE ${PORT}

ENTRYPOINT ["pwsh", "-NoLogo", "-Command", "param([int]$p=$env:PORT); ./task.ps1 run -Port $p"]
