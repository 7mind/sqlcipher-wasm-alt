#!/usr/bin/env bash

echo "Starting HTTP server on http://localhost:8000"
echo "Press Ctrl+C to stop"
echo ""
echo "Open http://localhost:8000 in your browser to test"
echo ""

cd www && python3 -m http.server 8000
