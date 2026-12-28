# Observed deployment configuration

Evidence: terminal output captured by Ziyuan Zeng, December 9, 2026 (America/Los_Angeles).

| Package | Installed version |
|---|---|
| ros-humble-cartographer | 2.0.9004-1jammy.20260226.010834 |
| ros-humble-cartographer-ros | 2.0.9002-1jammy.20261110.122816 |
| ros-humble-cartographer-ros-msgs | 2.0.9002-1jammy.20261105.203051 |
| ros-humble-turtlebot3-cartographer | 2.3.7-1jammy.20261110.130518 |

Observed file: `/opt/ros/humble/share/turtlebot3_cartographer/config/turtlebot3_lds_2d.lua`.

| Option | Observed value |
|---|---|
| MAP_BUILDER.use_trajectory_builder_2d | true |
| use_odometry | true |
| TRAJECTORY_BUILDER_2D.use_imu_data | false |
| TRAJECTORY_BUILDER_2D.use_online_correlative_scan_matching | true |
| TRAJECTORY_BUILDER_2D.min_range | 0.12 m |
| TRAJECTORY_BUILDER_2D.max_range | 3.5 m |
| missing_data_ray_length | 3 m |
| motion_filter.max_angle_radians | math.rad(0.1) |
| POSE_GRAPH.constraint_builder.min_score | 0.65 |
| global_localization_min_score | 0.70 |
| map_frame | map |
| tracking_frame | imu_link |
| published_frame / odom_frame | odom |
| provide_odom_frame | false |

The top-level file includes `map_builder.lua` and `trajectory_builder.lua`. The line setting `optimize_every_n_nodes=0` is commented out, so it does not disable global optimization.

Source inspection used the corresponding ROS 2 Cartographer release tag `2.0.9004`, commit `1489fc933b6e0b1da936ca08af462abe559dd02e`:
https://github.com/ros2/cartographer/tree/1489fc933b6e0b1da936ca08af462abe559dd02e

The scan matcher, occupied-space cost, rotation/translation cost functors, local trajectory builder, constraint builder and pose graph implementation were read. This establishes a mathematical mapping to the same-version release source, not a byte-for-byte binary certification.

Pending local capture: `trajectory_builder_2d.lua`, `pose_graph.lua`, and actual launch configuration/overrides. Numerical defaults in upstream files have not been promoted to observed runtime values.
