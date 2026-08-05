#!/bin/bash
# Script to launch Gazebo with the correct paths

PROJECT_DIR="/home/bu10agent/Documents/kvn/gazebo_ctrl/ardupilot_follow_mode"

# Add our custom models to Gazebo resource path
export GZ_SIM_RESOURCE_PATH="${PROJECT_DIR}/models:$HOME/gz_ws/src/ardupilot_gazebo/models:$HOME/gz_ws/src/ardupilot_gazebo/worlds:$GZ_SIM_RESOURCE_PATH"
export GZ_SIM_SYSTEM_PLUGIN_PATH="$HOME/gz_ws/src/ardupilot_gazebo/build:$GZ_SIM_SYSTEM_PLUGIN_PATH"

echo "========================================="
echo "Starting Gazebo with 3 drones..."
echo "World File: ${PROJECT_DIR}/iris_runway_follow.sdf"
echo "========================================="

# Start Gazebo with the custom world file
gz sim -v4 -r "${PROJECT_DIR}/iris_runway_follow.sdf"
