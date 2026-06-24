#!/bin/bash
echo "🔧 Setting up Novax locally..."
cp backend/.env.example backend/.env
echo "⚠️  Edit backend/.env with your values, then run:"
echo "   docker compose -f docker/docker-compose.yml up -d"
echo "   Swagger: http://localhost:3000/api/docs"
