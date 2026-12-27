# Start from a small image that already has Nginx
FROM nginx:stable-alpine
# Replace the default settings with ours
COPY default.conf /etc/nginx/conf.d/default.conf
# Copy the page and its JavaScript to the folder Nginx serves
COPY index.html app.js /usr/share/nginx/html/
