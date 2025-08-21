# Frontend-Backend Integration Guide

## Overview

This guide explains how to integrate the React frontend with the Django backend for the portfolio website. The frontend is built with React, TypeScript, and Vite, while the backend uses Django and Django REST Framework.

## API Endpoints

### Projects

```
GET /api/projects/                  # List all projects
GET /api/projects/?category=web-dev  # Filter projects by category
GET /api/projects/{slug}/            # Get project details
GET /api/projects/technologies/      # List all technologies
```

### Research

```
GET /api/research/                  # List all publications
GET /api/research/?featured=true    # Get featured publications
GET /api/research/{id}/             # Get publication details
```

### Contact

```
POST /api/contact/                  # Submit contact form
```

## Frontend Integration

### 1. API Service Setup

Create a service file in the frontend project to handle API requests:

```typescript
// src/services/api.ts

const API_URL = 'http://localhost:8000/api';

export const fetchProjects = async (category = 'all') => {
  const url = category === 'all' 
    ? `${API_URL}/projects/` 
    : `${API_URL}/projects/?category=${category}`;
  
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error('Failed to fetch projects');
  }
  return response.json();
};

export const fetchProjectDetail = async (slug: string) => {
  const response = await fetch(`${API_URL}/projects/${slug}/`);
  if (!response.ok) {
    throw new Error('Failed to fetch project details');
  }
  return response.json();
};

export const fetchResearch = async (featured = false) => {
  const url = featured 
    ? `${API_URL}/research/?featured=true` 
    : `${API_URL}/research/`;
  
  const response = await fetch(url);
  if (!response.ok) {
    throw new Error('Failed to fetch research');
  }
  return response.json();
};

export const submitContactForm = async (formData: {
  name: string;
  email: string;
  subject: string;
  message: string;
}) => {
  const response = await fetch(`${API_URL}/contact/`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(formData),
  });
  
  if (!response.ok) {
    throw new Error('Failed to submit contact form');
  }
  
  return response.json();
};
```

### 2. Update Projects Page

Modify the Projects page to fetch data from the backend:

```typescript
// src/pages/Projects.tsx (partial update)
import { useState, useEffect } from 'react';
import { fetchProjects } from '../services/api';

const Projects = () => {
  const [filter, setFilter] = useState('all');
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const getProjects = async () => {
      try {
        setLoading(true);
        const data = await fetchProjects(filter);
        setProjects(data.results || data);
        setError(null);
      } catch (err) {
        console.error('Error fetching projects:', err);
        setError('Failed to load projects. Please try again later.');
      } finally {
        setLoading(false);
      }
    };

    getProjects();
  }, [filter]);

  // Rest of the component remains the same
};
```

### 3. Update Contact Form

Modify the Contact form to submit data to the backend:

```typescript
// src/pages/Contact.tsx (partial update)
import { useState } from 'react';
import { submitContactForm } from '../services/api';

const Contact = () => {
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    subject: '',
    message: '',
  });

  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitSuccess, setSubmitSuccess] = useState(false);
  const [submitError, setSubmitError] = useState(null);

  const handleChange = (e) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value,
    });
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setIsSubmitting(true);
    setSubmitError(null);
    
    try {
      await submitContactForm(formData);
      setSubmitSuccess(true);
      
      // Reset form
      setFormData({
        name: '',
        email: '',
        subject: '',
        message: '',
      });
    } catch (error) {
      console.error('Error submitting form:', error);
      setSubmitError('Failed to send message. Please try again later.');
    } finally {
      setIsSubmitting(false);
    }
  };

  // Rest of the component remains the same
};
```

## Running the Full Stack Application

### 1. Start the Backend Server

```bash
# Navigate to the backend directory
cd backend

# Activate the virtual environment
# Windows
venv\Scripts\activate

# Start the Django server
python manage.py runserver
```

The backend will be available at http://localhost:8000/

### 2. Start the Frontend Development Server

```bash
# Navigate to the frontend directory
cd frontend

# Install dependencies (if not already done)
npm install

# Start the development server
npm run dev
```

The frontend will be available at http://localhost:5173/

## Authentication for Admin Access

To access the Django admin interface:

1. Create a superuser if you haven't already:
   ```bash
   python manage.py createsuperuser
   ```

2. Navigate to http://localhost:8000/admin/ and log in with your superuser credentials

3. Use the admin interface to manage projects, research publications, and contact messages

## Deployment Considerations

1. For production, build the React frontend:
   ```bash
   cd frontend
   npm run build
   ```

2. Configure Django to serve the built frontend files or use a separate web server

3. Set up proper environment variables for production settings

4. Configure a production database (PostgreSQL recommended)

5. Set up proper email backend for contact form submissions