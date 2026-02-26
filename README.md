# Server Performance Stats

https://github.com/rafael-qsantos/ServerPerformanceStats

A bash script that analyzes basic server performance stats. You should be able to run the script on any Linux server and it gives you the following stats:

## Requirements

This project is based on the [roadmap.sh Server Stats](https://roadmap.sh/projects/server-stats) project.

### Core Features (Required)

- Total CPU usage
- Total memory usage (Free vs Used including percentage)
- Total disk usage (Free vs Used including percentage)
- Top 5 processes by CPU usage
- Top 5 processes by memory usage

### Additional Features (Stretch Goals)

- OS version and kernel information
- System uptime
- Load average (1m, 5m, 15m)
- Logged in users
- Failed login attempts

## Features

This script provides a comprehensive overview of server performance including:

- **CPU Monitoring**: Tracks CPU usage percentages and processor count
- **Memory Analysis**: Displays total, used, free, and available memory with percentages
- **Disk Usage**: Shows root partition usage
- **Process Monitoring**: Lists top 5 processes by CPU and memory consumption
- **System Information**: OS version, kernel, uptime, load average
- **Security Stats**: Currently logged in users and failed login attempts

## Usage

```bash
# Make the script executable
chmod +x server-stats.sh

# Run the script
./server-stats.sh
```

## Sample Output

```
========================================
     Server Performance Statistics     
========================================
========== OS Info ==========
OS: Ubuntu 24.04.4 LTS (Noble Numbat)
Kernel: 6.17.0-14-generic

========== Uptime ==========
up 14 minutes

========== Load Average ==========
Load (1m, 5m, 15m): 2.77, 1.69, 1.00

========== CPU Usage ==========
Total CPU Usage: 25.00%
CPU Count: 12

========== Memory Usage ==========
Total Memory: 31.04 GB
Used: 5.08 GB (16.37%)
Free: 20.79 GB (83.63%)
Available: 25.95 GB (83.63%)

========== Disk Usage ==========
Filesystem      Size      Used      Avail     Use%
/dev/nvme0n1p6  469G      201G      244G      46%

========== Top 5 Processes by CPU ==========
PID        CPU%       MEM%       COMMAND
12345      25.0       5.0        some_process

========== Top 5 Processes by Memory ==========
PID        CPU%       MEM%       COMMAND
12346      10.0       8.0        another_process
```

## Learning Outcomes

Once you have completed this project, you will have some basic knowledge on:

- Reading and parsing Linux system files (`/proc/stat`, `/proc/meminfo`)
- Using command-line tools (`free`, `df`, `ps`, `uptime`, `who`)
- Bash scripting fundamentals (functions, variables, error handling)
- Data formatting and presentation in terminal output

## Technologies Used

- Bash
- Linux system commands (`free`, `df`, `ps`, `uptime`, `who`)
- `/proc` filesystem
- AWK for data processing

## Contributing

Feel free to extend this script with additional metrics like:

- Network interface statistics
- I/O statistics (iostat)
- Active connections (ss/netstat)
- Running services/systemd
- Disk I/O per process
