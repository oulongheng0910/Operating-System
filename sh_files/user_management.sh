#!/bin/bash
################################################################################
# Script 1: User Management Script
# File: user_management.sh
# Description: Creates users, groups, and directories with proper permissions
################################################################################

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RESET='\033[0m'

# Check if script is run as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}ERROR: This script must be run as root (use sudo)${RESET}"
    exit 1
fi

echo -e "${BLUE}========================================${RESET}"
echo -e "${BLUE}   User Management Script${RESET}"
echo -e "${BLUE}========================================${RESET}\n"

# Step 1: Create a new group
while true; do
    echo -e "${YELLOW}Step 1: Create a new group${RESET}"
    read -p "Enter the group name: " groupname
    
    # Check if group name is empty
    if [ -z "$groupname" ]; then
        echo -e "${RED}ERROR: Group name cannot be empty!${RESET}\n"
        continue
    fi
    
    # Check if group already exists using getent
    if getent group "$groupname" > /dev/null 2>&1; then
        echo -e "${RED}ERROR: Group '$groupname' already exists!${RESET}"
        echo -e "${RED}Please try another group name.${RESET}\n"
    else
        # Create the group
        groupadd "$groupname"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ Group '$groupname' created successfully!${RESET}\n"
            break
        else
            echo -e "${RED}ERROR: Failed to create group '$groupname'${RESET}\n"
        fi
    fi
done

# Step 2: Create a new user
while true; do
    echo -e "${YELLOW}Step 2: Create a new user${RESET}"
    read -p "Enter the username: " username
    
    # Check if username is empty
    if [ -z "$username" ]; then
        echo -e "${RED}ERROR: Username cannot be empty!${RESET}\n"
        continue
    fi
    
    # Check if user already exists using getent
    if getent passwd "$username" > /dev/null 2>&1; then
        echo -e "${RED}ERROR: User '$username' already exists!${RESET}"
        echo -e "${RED}Please try another username.${RESET}\n"
    else
        # Create the user with bash shell and add to the group
        useradd -m -s /bin/bash -g "$groupname" "$username"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ User '$username' created successfully!${RESET}"
            echo -e "${GREEN}✓ User '$username' added to group '$groupname'${RESET}\n"
            break
        else
            echo -e "${RED}ERROR: Failed to create user '$username'${RESET}\n"
        fi
    fi
done

# Step 3: Set password for the user
echo -e "${YELLOW}Step 3: Set password for user '$username'${RESET}"
while true; do
    passwd "$username"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Password set successfully for user '$username'${RESET}\n"
        break
    else
        echo -e "${RED}ERROR: Failed to set password. Please try again.${RESET}\n"
    fi
done

# Step 4: Verify user is member of the group
echo -e "${YELLOW}Step 4: Verify user membership${RESET}"
if groups "$username" | grep -q "$groupname"; then
    echo -e "${GREEN}✓ User '$username' is a member of group '$groupname'${RESET}\n"
else
    echo -e "${RED}ERROR: User is not a member of the group!${RESET}\n"
    exit 1
fi

# Step 5: Create directory at root with same name as user
echo -e "${YELLOW}Step 5: Create directory at root${RESET}"
directory="/$username"

if [ -d "$directory" ]; then
    echo -e "${YELLOW}WARNING: Directory '$directory' already exists${RESET}\n"
else
    mkdir "$directory"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Directory '$directory' created successfully!${RESET}\n"
    else
        echo -e "${RED}ERROR: Failed to create directory '$directory'${RESET}\n"
        exit 1
    fi
fi

# Step 6: Set ownership of directory to user and group
echo -e "${YELLOW}Step 6: Set ownership of directory${RESET}"
chown "$username":"$groupname" "$directory"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Ownership set to $username:$groupname${RESET}\n"
else
    echo -e "${RED}ERROR: Failed to set ownership${RESET}\n"
    exit 1
fi

# Step 7: Set permissions - full control for owner and group (770)
echo -e "${YELLOW}Step 7: Set permissions for directory${RESET}"
chmod 770 "$directory"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Permissions set to 770 (rwxrwx---)${RESET}"
    echo -e "${GREEN}  Owner: Full control${RESET}"
    echo -e "${GREEN}  Group: Full control${RESET}"
    echo -e "${GREEN}  Others: No access${RESET}\n"
else
    echo -e "${RED}ERROR: Failed to set permissions${RESET}\n"
    exit 1
fi

# Step 8: Set sticky bit to ensure only owner can delete files
echo -e "${YELLOW}Step 8: Set sticky bit on directory${RESET}"
chmod +t "$directory"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Sticky bit set successfully${RESET}"
    echo -e "${GREEN}  Only the owner of a file can delete it${RESET}\n"
else
    echo -e "${RED}ERROR: Failed to set sticky bit${RESET}\n"
    exit 1
fi

# Summary
echo -e "${BLUE}========================================${RESET}"
echo -e "${BLUE}   Summary${RESET}"
echo -e "${BLUE}========================================${RESET}"
echo -e "${GREEN}Group created:      $groupname${RESET}"
echo -e "${GREEN}User created:       $username${RESET}"
echo -e "${GREEN}User's shell:       /bin/bash${RESET}"
echo -e "${GREEN}User's group:       $groupname${RESET}"
echo -e "${GREEN}Directory created:  $directory${RESET}"
echo -e "${GREEN}Directory owner:    $username:$groupname${RESET}"
echo -e "${GREEN}Directory perms:    770 + sticky bit${RESET}"
echo -e "${BLUE}========================================${RESET}\n"

# Display final permissions
echo -e "${YELLOW}Final directory details:${RESET}"
ls -ld "$directory"

echo -e "\n${GREEN}✓ User management completed successfully!${RESET}\n"


