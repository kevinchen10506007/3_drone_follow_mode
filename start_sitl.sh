#!/bin/bash
# Script to setup models and start 3 SITL instances for Follow mode

PROJECT_DIR="/home/bu10agent/Documents/kvn/gazebo_ctrl/ardupilot_follow_mode"
BASE_MODEL_DIR="$HOME/gz_ws/src/ardupilot_gazebo/models/iris_with_gimbal"
MODELS_DIR="${PROJECT_DIR}/models"

echo "========================================="
echo "1. Generating Custom Drone Models..."
echo "========================================="
for i in 1 2 3; do
    DRONE_NAME="iris_drone${i}"
    DRONE_DIR="${MODELS_DIR}/${DRONE_NAME}"
    mkdir -p "${DRONE_DIR}"
    
    # Create model.config
    cat <<EOF > "${DRONE_DIR}/model.config"
<?xml version="1.0"?>
<model>
  <name>${DRONE_NAME}</name>
  <version>1.0</version>
  <sdf version="1.9">model.sdf</sdf>
  <description>${DRONE_NAME}</description>
</model>
EOF

    # Copy and modify model.sdf to bind to different fdm_port_in
    PORT=$(( 9002 + (i-1)*10 ))
    cat "${BASE_MODEL_DIR}/model.sdf" | \
      sed "s/<model name=\"iris_with_gimbal\">/<model name=\"${DRONE_NAME}\">/g" | \
      sed "s/<fdm_port_in>9002<\/fdm_port_in>/<fdm_port_in>${PORT}<\/fdm_port_in>/g" > "${DRONE_DIR}/model.sdf"
      
    echo "Generated ${DRONE_NAME} on port ${PORT}"
done

echo "========================================="
echo "2. Creating Follower Parameter Files..."
echo "========================================="
cat <<EOF > "${PROJECT_DIR}/follower1.parm"
FOLL_ENABLE 1
FOLL_SYSID 1
FOLL_OFS_X -5
FOLL_OFS_Y -5
FOLL_OFS_Z 0
EOF

cat <<EOF > "${PROJECT_DIR}/follower2.parm"
FOLL_ENABLE 1
FOLL_SYSID 1
FOLL_OFS_X -5
FOLL_OFS_Y 5
FOLL_OFS_Z 0
EOF

echo "========================================="
echo "3. Starting SITL Instances..."
echo "========================================="

# Start Leader (SYSID 1)
# Forwarding telemetry to Followers (UDP ports 14560 and 14570)
echo "Starting Leader (Drone 1)..."
sim_vehicle.py -v ArduCopter -f gazebo-iris -I0 --sysid 1 --out=127.0.0.1:14560 --out=127.0.0.1:14570 -M --map --console &
sleep 5

# Start Follower 1 (SYSID 2)
echo "Starting Follower 1 (Drone 2)..."
sim_vehicle.py -v ArduCopter -f gazebo-iris -I1 --sysid 2 --add-param-file="${PROJECT_DIR}/follower1.parm" -M &
sleep 5

# Start Follower 2 (SYSID 3)
echo "Starting Follower 2 (Drone 3)..."
sim_vehicle.py -v ArduCopter -f gazebo-iris -I2 --sysid 3 --add-param-file="${PROJECT_DIR}/follower2.parm" -M &

echo "========================================="
echo "All 3 SITL instances have been started!"
echo "Leader is SYSID 1, Followers are SYSID 2 and SYSID 3."
echo "========================================="
