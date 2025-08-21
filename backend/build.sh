#!/usr/bin/env bash
# exit on error
set -o errexit

### 🔹 Backend (Django) Setup
echo "📦 Installing Python dependencies..."
pip install -r requirements.txt

echo "⚡ Running Django collectstatic..."
python manage.py collectstatic --no-input

echo "⚡ Running Django migrations..."
python manage.py migrate

### 🔹 Frontend (Vite + React) Setup
echo "📦 Installing Node dependencies..."
cd frontend   # 👈 adjust if your React project is in another folder
npm install

echo "⚡ Building Vite frontend..."
npm run build

# Move built frontend into Django's static files (so Django can serve it)
echo "📂 Copying frontend build to Django static..."
cp -r dist/* ../static/   # adjust target folder if your Django static path is different

echo "✅ Build completed successfully!"
