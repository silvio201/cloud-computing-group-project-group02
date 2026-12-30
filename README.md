# Prometheus and Grafan Project Group 02

## Setup Portainer and Open-Source Applications

In this step-by-step guide, you will setup Portainer and use Portainer to start Immich and Nextcloud with its required services like database or Redis.

### Prerequisites

This tutorial assumes that docker and docker-compose is already installed on your system. If not follow the official instructions on how to install them on your system:

1. Docker: https://docs.docker.com/engine/install/
2. Docker Compose: https://docs.docker.com/compose/install/

### Portainer

Portainer is a software making it easier to manage Container Stacks, their volumes and network configurations. It also supports administration of multiple docker hosts, although this is not required for our project. Portainer itself also runs inside a container via docker and uses the docker socket in order to administrate docker containers itself.

1. Pull and start Portainer container. This command creates a persistent volume to store Portainers data and maps the port 9000 to the localhost port 9000. Additionally, the docker socket is also mapped into the container.
   
   1. **Linux**: Run the command:
 
   ```console
   sudo docker run -d -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer-ce:lts
   ```
   2. **Windows**: Run the command:

   ```console
   docker run -d -p 9000:9000 --name=portainer --restart=always -v /var/run/docker.sock:/var/run/docker.sock -v portainer_data:/data portainer/portainer-ce:lts
   ```
   
2. Open http://localhost:9000
3. You should now see the Portainer Setup page:
   ![](./assets/Portainer_1_Setup.png)
4. Enter a username and password as you desire.
5. The setup token can be acquired by running the command:
   
   ```console
   sudo docker logs portainer
   ```
   
   You should find an entry like:
   ``setup_token=364ff59a5...0c5a5f``
   
   Copy the token and paste it into the Web UI.
6. Click 'Create User' and if you took too long just restart the Portainer container and resume step 2-6.
7. When asked you do not need to activate Edge.
8. You should now see something like this:
   ![](./assets/Portainer_2_Setup.png)
9. Click on 'Getting Started' and now you should see something like this:
   ![](./assets/Portainer_3_Setup.png)
10. Portainer is now connected to the local Docker installation and can be used to instrument applications.
11. At last create a new network to make communication between our containers easier (see screenshot)
   ![](./assets/Portainer_setup_network.png)

### Add GitHub as Source in Portainer

In this section we will add this GitHub repository as a source in Portainer. This will simplify the setup of stacks in the future.

1. Open http://localhost:9000
2. Navigate to Sources
   ![](./assets/Portainer_4_Sources.png)
3. Click 'Add New'
4. Enter a name and the URL. You can disable authentication since this is a public repository.
   ![](./assets/Portainer_5_Sources.png)
5. Click 'Continue' and then 'Create'

### Immich

Immich is an open-source software providing a Google Photos like functionality. It manages Images and Videos, you can create Albums and the machine learning software identifies faces and groups them accordingly.
Our Immich instance consists of the Immich Server, the Immich machine learning container, a redis key-value storage and a postgres database. These 4 containers will be hosted in a single stack.

Before we configure Immich we will first setup a virtual disk which we will use later for test purposes:

Setup virtual disk (Linux)
1. Open a terminal in the cloned repository and navigate into ./immich
2. Run the following command:
   ```console
   sudo ./0_Linux_create-virtual-disk.sh 2G "$PWD/immich.img" /mnt/immich-disk 33:33
   ```
3. This creates a virtual disk and mounts it under /mnt/immich-disk

To remove the disk again (for example if something went wrong), run:
```console
sudo ./0_Linux_delete-virtual-disk.sh "$PWD/immich.img" /mnt/immich-disk
```

**Note:** The disk is not mounted again after a reboot (unless it was created with `ADD_FSTAB=1`). The containers would then silently write to the system disk. Check with `findmnt /mnt/immich-disk` before starting them.

**Manual remounting** (run in the repository root)
```console
sudo mount -o loop,rw immich/immich.img /mnt/immich-disk
sudo docker restart immich_server node-exporter
```

Setup virtual disk (Windows)

This requires a PowerShell with administrator rights and the Hyper-V PowerShell module.
1. Open PowerShell in the cloned repository and navigate into ./immich
2. Run the following command:
   ```console
   .\0_Windows_Create-VirtualDisk.ps1 -Size 2G -ImagePath "$PWD\immich.vhdx" -MountPath "C:\mnt\immich-disk" -OwnerUidGid "33:33"
   ```
3. This creates a virtual disk and mounts it under C:\mnt\immich-disk

To remove the disk again, run:
```console
.\0_Windows_Remove-VirtualDisk.ps1 -ImagePath "$PWD\immich.vhdx" -MountPath "C:\mnt\immich-disk"
```

1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
   ![](./assets/Immich_1.png)
4. Click 'Add Stack'
5. Enter as name "immich" for the new stack.
6. For Build Method choose 'Repository' and enter the following:
   ![](./assets/Immich_2.png)
   **Windows only:** add the environment variable `UPLOAD_LOCATION` with the value `C:/mnt/immich-disk/immich`. On Linux no variable is needed.
   This pulls the 'docker-compose.yml' and 'stack.env' file from the immich folder in the GitHub repository and deploys the stack with this information. **Important**: Since this is a test setup the database passwords are set to 'postgres'. In a production environment such passwords should of course not be used.
7. Click 'Deploy the stack'. This automatically pulls all required images and starts the containers with the predefined configuration.
8. After the deployment is finished, you should see something like this:
   ![](./assets/Immich_3.png)
9. Open http://localhost:2283 in a new tab.
   ![](./assets/Immich_4.png)
10. Click 'Getting Started', enter your credentials and click 'Sign Up'.
11. Immich is now up and running and can be configured as you desire.
    ![](./assets/Immich_5.png)

### Nextcloud

Nextcloud is an open-source file hosting service, which provides the capabilities to store files. Give other user access to those files and collaborate on them. Also tools make it possible to sync files from end devices to your Nextcloud account.
Our instance uses a MariaDB to store its data and the configuration provided should **NOT** be used as is in productive environments.

Before we configure Nextcloud we will first setup a virtual disk which we will use later for test purposes:

Setup virtual disk (Linux)
1. Open a terminal in the cloned repository and navigate into ./nextcloud
2. Run the following command:
   ```console
   sudo ./0_Linux_create-virtual-disk.sh 2G "$PWD/nextcloud.img" /mnt/nextcloud-disk 33:33
   ```
3. This creates a virtual disk and mounts it under /mnt/nextcloud-disk

To remove the disk again (for example if something went wrong), run:
```console
sudo ./0_Linux_delete-virtual-disk.sh "$PWD/nextcloud.img" /mnt/nextcloud-disk
```

**Note:** The disk is not mounted again after a reboot (unless it was created with `ADD_FSTAB=1`). The containers would then silently write to the system disk. Check with `findmnt /mnt/nextcloud-disk` before starting them.

**Manual remounting** (run in the repository root)
```console
sudo mount -o loop,rw nextcloud/nextcloud.img /mnt/nextcloud-disk
sudo docker restart nextcloud-app-1 node-exporter
```

Setup virtual disk (Windows)

This requires a PowerShell with administrator rights and the Hyper-V PowerShell module.
1. Open PowerShell in the cloned repository and navigate into ./nextcloud
2. Run the following command:
   ```console
   .\0_Windows_Create-VirtualDisk.ps1 -Size 2G -ImagePath "$PWD\nextcloud.vhdx" -MountPath "C:\mnt\nextcloud-disk" -OwnerUidGid "33:33"
   ```
3. This creates a virtual disk and mounts it under C:\mnt\nextcloud-disk

To remove the disk again, run:
```console
.\0_Windows_Remove-VirtualDisk.ps1 -ImagePath "$PWD\nextcloud.vhdx" -MountPath "C:\mnt\nextcloud-disk"
```

Setup of nextcloud
1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
4. Click 'Add Stack'
5. Enter as name "nextcloud"
6. For Build Method choose 'Repository' and enter the following:
   ![](./assets/Nextcloud_1.png)
   **Windows only:** add the environment variable `NEXTCLOUD_DATA` with the value `C:/mnt/nextcloud-disk`. On Linux no variable is needed.
7. Click 'Deploy the stack'. This automatically pulls all required images and starts the containers with the predefined configuration.
8. After the deployment is finished, you should see something like this:
   ![](./assets/Nextcloud_2.png)
9. Open http://localhost:8080 in a new tab
10. Enter your credentials and click 'Continue'
  - User: admin 
  - Password: nextcloud
11. Press 'Skip' when asked for Recommended Apps.
12. Congrats, your Nextcloud Instance is up and running.

### Monitoring: Prometheus & NextCloud Exporter

Prometheus is an open-source monitoring system that retrieves (scrapes) time-series data (metrics) from targets at fixed intervals, stores it, and makes it available for querying. In this project, it serves as the central repository for measurement data—which will later be used, among other things, by the Nextcloud exporter.

### Setup
1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
4. Click 'Add Stack'
5. Enter as name "monitoring"
6. For Build Method choose 'Repository' and enter the following:
![](assets/Prometheus_setup.png)
8. Click 'Deploy the stack'. This automatically pulls all required images and starts the containers with the predefined configuration.
9. After the deployment is finished, you should see something like this:
![](assets/Prometheus_setup_2.png)

#### Disk alerts (override for Windows)

Prometheus raises an alert if the system disk or one of the two virtual disks is at least 90 % full. For the virtual disks it also alerts if the disk is not mounted. The rules identify a disk by its mountpoint as reported by `node_exporter`:

| Variable | Disk | Default (Linux) |
|---|---|---|
| `HOST_DISK_MOUNT` | system disk | `/` |
| `IMMICH_DISK_MOUNT` | Immich virtual disk | `/mnt/immich-disk` |
| `NEXTCLOUD_DISK_MOUNT` | Nextcloud virtual disk | `/mnt/nextcloud-disk` |

On Linux nothing has to be configured. On Windows, Docker runs inside a virtual machine, so the mountpoints differ:

1. Deploy the monitoring stack, open http://localhost:9090 and run the query `node_filesystem_size_bytes`.
2. Find the entries for your disks and note the value of their `mountpoint` label. Drive `C:` usually appears as `/mnt/host/c`. The virtual disks can be recognised by their size of about 2 GB.
3. In Portainer open the stack `monitoring`, add the variables from the table with these values under "Environment variables" and redeploy the stack.
4. Check on http://localhost:9090/rules that the queries contain your values.

#### Prepare NextCloud for export
Nextcloud does not have its own Prometheus metrics. The `nextcloud-exporter` reads them via
Nextcloud's Server Info interface. This requires two one-time configurations, which
are performed using `occ` (Nextcloud's command-line tool) within the running container.
Since NextCloud does not have a direct interface with Prometheus, there is a separate container for the export. To use this container, authentication must be configured. This is handled using a token. 
1. Create the token Windows/Linux:

Windows
```console
$TOKEN = -join ((1..32) | ForEach-Object { '{0:x2}' -f (Get-Random -Maximum 256) })
$TOKEN
```
- You should find an entry like:
``PS C:\WINDOWS\system32> $TOKEN
059f33d5fe68...ace034cbdf92c161f``
- Copy the number under $TOKEN

Linux
```console
TOKEN=$(openssl rand -hex 32)
echo "$TOKEN"
```
- The token is printed but is also stored in the $TOKEN variable which can be used in the next section to set the access token

2. Set the Acess token
```console
sudo docker exec -u www-data nextcloud-app-1 php occ config:app:set serverinfo token --value "$TOKEN"
```
This executes `docker exec -u www-data nextcloud-app-1` executes a command in the running Nextcloud container as the `www-data` user (the user of the web server that hosts Nextcloud). 
Then executes `php occ config:app:set serverinfo token` stores a token for the `serverinfo` app, which provides the monitoring data.
- The exporter signs in using this token. This way, no admin password needs to be included in the configuration,
  and the token grants access only to the monitoring data.
- `$TOKEN` is a random value. It must be set identically in Portainer as the environment variable `NEXTCLOUD_AUTH_TOKEN`.

3. Set the enviromental variable.
- Go to Stack. 
- Open monitoring.
- Click on Edit stacks setting.
![](assets/Prometheus_setup_3.png)
- Scroll down to Environment variables and enter following: 
![](assets/Prometheus_setup_4.png)
Use for value the copied token from the console
- Click 'Save setting'
- Stop and rerun the Stack monitoring.

#### Testing Exports
1. Open http://localhost:9090. There you find the Prometheus interface.
2. Go to http://localhost:9090/targets here you can see if the exporters are up.

### Visualising the Data (Grafana)

#### Setup
1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
4. Click 'Add Stack'
5. Enter as name: "visualisation"
![](assets/grafana_setup_1.png)
6. Click Deploy and wait grafana container is running

#### Grafana
1. Open Grafana (http://localhost:3000/)
2. Default User: "admin" with Default Password: "admin" 
3. Go to Dashboards and import the dashboard under visualisation named Overview_Dashboard.json
![](assets/grafana_dashboard_1.png)
![](assets/grafana_dashboard_2.png)
4. click Import
5. Under Dashboards the new Dashboard should now appear!
![](assets/grafana_dashboard_3.png)
6. Open the Dashboard and you can now see the metrics exported by Prometheus
![](assets/grafana_dashboard_4.png)

## Testing

This section shows how to inject faults on purpose to check that monitoring, alerting and remediation react as intended.

### Where to watch

| URL | Content |
|---|---|
| http://localhost:9090/alerts | State of all alert rules (inactive, pending, firing) |
| http://localhost:9093 | Alerts received by the Alertmanager |
| http://localhost:8025 | Mails sent to humans (Mailpit) |
| http://localhost:3000 | Grafana dashboard |

Alerts that can be solved by a restart (`ImmichDown`, `NextcloudDown`, `NextcloudUnreachable`) are sent to the Remediation Controller and do not create a mail themselves. All other alerts are sent by mail.

### Fault injection for Immich

The scripts are located in `fault-injection/immich`. They are written for Linux, require the whole setup from above to be running and must be executed with `sudo`:

```console
cd fault-injection/immich
sudo ./01_stop-server.sh
```

| Script | Injected fault | Solvable by restart | Expected behaviour |
|---|---|---|---|
| `01_stop-server.sh` | The Immich server container is stopped | yes | `ImmichDown` fires and the Remediation Controller restarts the container. The script prints the time until Immich answers again (time to recovery). |
| `02_repeated-stop.sh` | The server is stopped again after every recovery (5 rounds) | yes, up to the retry limit | The controller stops restarting after its maximum number of retries and escalates. |
| `03_broken-storage.sh` | The `.immich` marker files, which Immich checks on startup, are renamed | no | Immich fails to start after every restart. A human has to step in. |
| `04_disk-full.sh` | The Immich virtual disk is filled to about 93 % | no | `ImmichDiskFastVoll` fires and a mail is sent. |

Without a running Remediation Controller the container is not restarted automatically. After `01_stop-server.sh` you can start it yourself with `sudo docker start immich_server`.

### Reset Immich

Run the reset script after a test, especially after `03_broken-storage.sh` and `04_disk-full.sh`. It removes the fill file, restores the marker files and restarts Immich. No photos are deleted.

```console
sudo ./reset.sh
```

### Fault injection for Nextcloud

The scripts are located in `fault-injection/nextcloud`. They are written for Linux and require the whole setup from above to be running. `nextcloud-upload.sh` uploads one file several times, `nextcloud-parallel-upload.sh` runs several of these uploads at the same time.

For the disk test create a file of 10 MB first:

```console
cd fault-injection/nextcloud
head -c 10M /dev/urandom > testfile.bin
```

| Command | Injected fault | Expected behaviour |
|---|---|---|
| `./nextcloud-parallel-upload.sh 30 ./nextcloud-upload.sh myJKU_white.png loadtest 30` | High load: 30 parallel connections with 30 uploads each | The load is visible in the CPU and RAM panels in Grafana. There is no alert rule for CPU or memory. |
| `./nextcloud-parallel-upload.sh 10 ./nextcloud-upload.sh testfile.bin loadtest 25` | Full disk: 10 parallel connections with 25 uploads each (about 2.5 GB, more than the 2 GB disk) | `NextcloudDiskFastVoll` fires and the Alertmanager sends a mail. Further uploads fail. A restart does not solve this. |

### Reset Nextcloud
All test data is stored in the folder "loadtest". In Nextcloud just delete this folder to free up space and then delete the trash.

