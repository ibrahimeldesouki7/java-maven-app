#!/usr/bin/env bash

sudo apt update && sudo apt upgrade -y
sudo apt install -y software-properties-common python3 python3-pip python3-venv python3-full curl
sudo add-apt-repository --yes --update ppa:ansible/ansible
sudo apt install -y ansible

echo "📂 Creating virtual environment for Python packages..."
VENV_DIR="$HOME/ansible-env"
python3 -m venv "$VENV_DIR"

echo "🐍 Activating virtual environment..."
source "$VENV_DIR/bin/activate"

echo "⬇️ Installing boto3 and botocore inside virtual environment..."
pip install --upgrade pip
pip install boto3 botocore

echo "✅ Setup complete!"