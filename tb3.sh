#!/usr/bin/env bash
set -eo pipefail
case "${1:-}" in
  robot|check|map|drive|save|nav) ;;
  *) echo 'Usage: bash scripts/tb3.sh robot|check|map|drive|save|nav [map basename without extension]' >&2; exit 2 ;;
esac
source /opt/ros/humble/setup.bash
if [[ -n ${TB3_SETUP:-} ]]; then
  source "$TB3_SETUP"
elif [[ $1 == robot && -f "$HOME/turtlebot3_ws/install/setup.bash" ]]; then
  source "$HOME/turtlebot3_ws/install/setup.bash"
fi
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-30}" ROS_LOCALHOST_ONLY=0
export TURTLEBOT3_MODEL=burger LDS_MODEL=LDS-02
base="${2:-$HOME/maps/trial1}"
case "$1" in
 robot)
   if pgrep -x turtlebot3_ros >/dev/null; then echo "Bringup already running"; exit 1; fi
   exec ros2 launch turtlebot3_bringup robot.launch.py ;;
 check)
   ros2 node list --no-daemon --spin-time 5
   for topic in /scan /odom; do
     timeout 15s ros2 topic echo "$topic" --once --qos-reliability best_effort --field header || { echo "Check $topic and DDS discovery"; exit 1; }
   done ;;
 map) exec ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=False ;;
 drive) exec ros2 run turtlebot3_teleop teleop_keyboard ;;
 save)
   if [[ -e $base.yaml || -e $base.pgm || -e $base.png ]]; then echo "Choose a new map name"; exit 1; fi
   mkdir -p "$(dirname "$base")"
   exec ros2 run nav2_map_server map_saver_cli -f "$base" ;;
 nav)
   [[ -s $base.yaml ]] || { echo "Missing $base.yaml"; exit 1; }
   exec ros2 launch turtlebot3_navigation2 navigation2.launch.py use_sim_time:=False map:="$base.yaml" ;;
esac
