#!/bin/bash
################################################################################
# Script 2: Download Manager Script
# File: download_manager.sh
# Description: Automatically organizes files by extension into category folders
################################################################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
RESET='\033[0m'

echo -e "${BLUE}========================================${RESET}"
echo -e "${BLUE}   Download Manager Script${RESET}"
echo -e "${BLUE}   File Organizer by Extension${RESET}"
echo -e "${BLUE}========================================${RESET}\n"

# Get current directory
current_dir=$(pwd)
echo -e "${CYAN}Working directory: $current_dir${RESET}\n"

# Counter for files moved
files_moved=0
folders_created=0

# Array to store created folders
declare -A created_folders

# Loop through all files in current directory
echo -e "${YELLOW}Scanning for files...${RESET}\n"

for file in *; do
    # Skip if it's a directory
    if [ -d "$file" ]; then
        continue
    fi
    
    # Skip if it's this script itself
    if [ "$file" == "$(basename "$0")" ]; then
        continue
    fi
    
    # Get the file extension
    if [[ "$file" == *.* ]]; then
        # File has an extension
        extension="${file##*.}"
        extension_lower=$(echo "$extension" | tr '[:upper:]' '[:lower:]')
        folder_name="${extension_lower}_files"
    else
        # File has no extension
        folder_name="no_extension"
    fi
    
    # Create folder if it doesn't exist
    if [ ! -d "$folder_name" ]; then
        mkdir "$folder_name"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ Created folder: $folder_name${RESET}"
            ((folders_created++))
            created_folders["$folder_name"]=1
        else
            echo -e "${RED}✗ Failed to create folder: $folder_name${RESET}"
            continue
        fi
    fi
    
    # Move file to the appropriate folder
    mv "$file" "$folder_name/"
    if [ $? -eq 0 ]; then
        echo -e "${CYAN}  → Moved: $file → $folder_name/${RESET}"
        ((files_moved++))
    else
        echo -e "${RED}✗ Failed to move: $file${RESET}"
    fi
done

# Summary
echo -e "\n${BLUE}========================================${RESET}"
echo -e "${BLUE}   Summary${RESET}"
echo -e "${BLUE}========================================${RESET}"
echo -e "${GREEN}Folders created: $folders_created${RESET}"
echo -e "${GREEN}Files moved:     $files_moved${RESET}"

if [ $folders_created -gt 0 ]; then
    echo -e "\n${YELLOW}Created folders:${RESET}"
    for folder in "${!created_folders[@]}"; do
        file_count=$(ls -1 "$folder" 2>/dev/null | wc -l)
        echo -e "${CYAN}  • $folder ($file_count files)${RESET}"
    done
fi

echo -e "${BLUE}========================================${RESET}\n"

if [ $files_moved -eq 0 ]; then
    echo -e "${YELLOW}No files to organize in the current directory.${RESET}\n"
else
    echo -e "${GREEN}✓ Download organization completed successfully!${RESET}\n"
fi

