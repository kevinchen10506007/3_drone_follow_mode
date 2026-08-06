#!/bin/bash
PROJECT_DIR="/home/bu10agent/Documents/kvn/gazebo_ctrl/ardupilot_follow_mode"

export PATH=$PATH:$HOME/ardupilot/Tools/autotest
export PATH=/usr/lib/ccache:$PATH
export GZ_SIM_RESOURCE_PATH="${PROJECT_DIR}/models:$HOME/gz_ws/src/ardupilot_gazebo/models:$HOME/gz_ws/src/ardupilot_gazebo/worlds:$GZ_SIM_RESOURCE_PATH"
export GZ_SIM_SYSTEM_PLUGIN_PATH="$HOME/gz_ws/src/ardupilot_gazebo/build:$GZ_SIM_SYSTEM_PLUGIN_PATH"

# 解決透過 SSH (PuTTY) 遠端連線時沒有螢幕輸出的問題
export DISPLAY=:0


echo "啟動 Gazebo..."
gz sim -v4 -r "${PROJECT_DIR}/iris_runway_follow.sdf"
