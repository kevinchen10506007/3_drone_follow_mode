#!/bin/bash
PROJECT_DIR="/home/bu10agent/Documents/kvn/gazebo_ctrl/ardupilot_follow_mode"

export PATH=$PATH:$HOME/ardupilot/Tools/autotest
export PATH=/usr/lib/ccache:$PATH

# 強制在背景直接啟動 ArduCopter，不嘗試開啟 xterm 視窗 (避免啟動失敗)
export SITL_RITW_TERMINAL="bash"
export DISPLAY=:0


echo "啟動 Drone 3 (Follower 2)..."
sim_vehicle.py -v ArduCopter -f JSON -I2 --sysid 3 --out=udpin:127.0.0.1:14572 --add-param-file="$HOME/ardupilot/Tools/autotest/default_params/gazebo-iris.parm" --add-param-file="${PROJECT_DIR}/follower2.parm" -M

