#!/bin/bash

# MongoDB connection URI without authentication
MONGO_URI="mongodb://admin:bambiYuna12%40%21@10.50.0.207:27017/go-mongodb?authSource=admin"

# Directory where backups will be stored temporarily
BACKUP_DIR="/tmp/mongodb_backup_$(date +%Y-%m-%d_%H-%M-%S)"

# Your S3 bucket name
S3_BUCKET="s3://mongo-backups-sjung"

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Dump the MongoDB database
mongodump --uri="$MONGO_URI" --out "$BACKUP_DIR"

if [ $? -eq 0 ]; then
    echo "MongoDB dump successful."

    # Upload to S3 bucket with public read permission
    aws s3 cp "$BACKUP_DIR" "$S3_BUCKET" --recursive --no-guess-mime-type

    if [ $? -eq 0 ]; then
        echo "Backup uploaded to S3 successfully."
        # Remove local backup folder
        rm -rf "$BACKUP_DIR"
    else
        echo "Error uploading backup to S3."
    fi
else
    echo "MongoDB dump failed."
    # Clean up anyway
    rm -rf "$BACKUP_DIR"
fi