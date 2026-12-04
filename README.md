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

1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
   ![](./assets/Immich_1.png)
4. Click 'Add Stack'
5. Enter a name (preferably immich) for the new stack.
6. For Build Method choose 'Repository' and enter the following:
   ![](./assets/Immich_2.png)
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

1. Open http://localhost:9000
2. Choose the 'local' environment.
3. Navigate to 'Stacks'
4. Click 'Add Stack'
5. Enter a fitting name (e.g. nextcloud)
6. For Build Method choose 'Repository' and enter the following:
   ![](./assets/Nextcloud_1.png)
7. Click 'Deploy the stack'. This automatically pulls all required images and starts the containers with the predefined configuration.
8. After the deployment is finished, you should see something like this:
   ![](./assets/Nextcloud_2.png)
9. Open http://localhost:8080 in a new tab
   ![](./assets/Nextcloud_3.png)
10. Enter your admin credentials and click 'Install'
11. Press 'Skip' when asked for Recommended Apps.
12. Congrats, your Nextcloud Instance is up and running.

#### Nextcloud-exporter

TODO
