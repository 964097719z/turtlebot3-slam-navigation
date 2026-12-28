# Indoor mapping and autonomous navigation with TurtleBot3

**Ziyuan Zeng · University of California, Merced**

I mapped a room with a physical TurtleBot3 Burger, saved the occupancy grid and reused it for three autonomous navigation goals. The work covers hardware recovery, ROS 2 communication between a Raspberry Pi and a Windows laptop, mapping and navigation tests.

| Cartographer mapping | Nav2 arrival |
|---|---|
| ![Room boundaries in RViz](01_Cartographer_Room_Map.webp) | ![RViz showing reached](03_Nav2_Goal_Reached.webp) |

## Results

- Cartographer produced an 85 × 97 cell grid at 0.05 m per cell. The saved grid spans 4.25 × 4.85 m including margins. Cell size describes resolution.
- The operator reported reaching all three selected goals. The screenshot documents one arrival. No independent position measurements or timing logs were collected.
- [Laser scan after restart](04_Nav2_After_Restart_LaserScan_Restored.webp) shows the live scan overlay. The optional Docking and Selector panels failed to load. Neither panel was used for these single-goal tests.

## Reproduce the experiment

Start with the [saved-map navigation guide](Quick_Guide.pdf) for complete manual instructions. The scripts below package the commands from the experiment for reuse. They have only been checked offline. The original room map files remain on the workstation. To run elsewhere, build your own map or transfer a matching YAML and PGM pair.

For a custom workspace, set `TB3_SETUP` to the absolute path of its install/setup.bash before running the script. Use the same `ROS_DOMAIN_ID` on both hosts (default 30). For WSL discovery issues, see the guide appendix.

Use Ubuntu 22.04 and ROS 2 Humble on both sides. The Pi needs turtlebot3_bringup in its ROS environment, an OpenCR running Burger firmware and an LDS-02. The laptop needs RViz, turtlebot3_cartographer, turtlebot3_teleop, turtlebot3_navigation2 and Nav2 including map_server. Set up DDS communication before driving. Run each command from the repository root on the indicated machine.

| Machine | Command | When to run |
|---|---|---|
| Pi | `bash tb3.sh robot` | Keep running throughout the experiment. |
| Laptop | `bash tb3.sh check` | Confirm live scan and odometry headers. |
| Laptop | `bash tb3.sh map` | Start Cartographer for a new room. |
| Laptop, separate terminal | `bash tb3.sh drive` | Drive slowly under supervision. Press space to stop, then Ctrl+C. |
| Laptop, separate terminal | `bash tb3.sh save ~/maps/trial1` | Save while Cartographer runs. Confirm success, then stop Cartographer. |
| Laptop | `bash tb3.sh nav ~/maps/trial1` | Set the initial pose, check wall alignment and select a goal in RViz. |

## Implementation notes

Reflashing the OpenCR with ROS 2 Burger firmware V230127R1 restored motor communication. Explicit Fast DDS peers allowed the laptop to discover the robot. The working setup used domain 30 and mirrored WSL networking.

During mapping, wheel odometry helped predict motion. Online correlative scan matching supplied an initial alignment for Ceres refinement. The 2D configuration disabled direct IMU input. During navigation, AMCL estimated the robot pose on the saved map and Nav2 planned and executed each route.

[Recorded package versions and Lua settings](Deployment_Record.md) · [ROBOTIS TurtleBot3](https://github.com/ROBOTIS-GIT/turtlebot3) · [Cartographer](https://github.com/ros2/cartographer) · [Nav2](https://github.com/ros-navigation/navigation2)

Based on the MESA Lab Summer 2024 SLAM log by Alan Kuang. Thanks to Sachin Giri for guidance. The launcher and instructions document the replication. The upstream projects provide the SLAM and navigation algorithms.
