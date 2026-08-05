#!/bin/bash
# Script to initialize Git repository and make initial commit

PROJECT_DIR="/home/bu10agent/Documents/kvn/gazebo_ctrl/ardupilot_follow_mode"

cd "${PROJECT_DIR}" || exit

echo "Initializing git repository in ${PROJECT_DIR}..."
git init

echo "Adding files to staging..."
git add iris_runway_follow.sdf start_sitl.sh start_gazebo.sh init_git.sh

# If models or parm files exist, add them too
if [ -d "models" ]; then
    git add models/
fi
if [ -f "follower1.parm" ]; then
    git add follower1.parm follower2.parm
fi

echo "Making initial commit..."
git commit -m "Initial commit: 3-drone Follow Mode setup for ArduPilot and Gazebo"

echo "Git setup complete."
