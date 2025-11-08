#!/usr/bin/env python3
"""Test script to start the server and see errors"""
import sys
import os

# Add backend to path
backend_dir = os.path.join(os.path.dirname(__file__), 'src', 'apps', 'backend')
sys.path.insert(0, backend_dir)
os.environ['PYTHONPATH'] = backend_dir

try:
    print("Attempting to import server...")
    from server import app
    print("Server imported successfully!")
    
    print("\nStarting server with Waitress on http://127.0.0.1:8080...")
    from waitress import serve
    print("Server is starting. Press Ctrl+C to stop.")
    serve(app, listen='127.0.0.1:8080', threads=4)
except Exception as e:
    print(f"Error: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)

