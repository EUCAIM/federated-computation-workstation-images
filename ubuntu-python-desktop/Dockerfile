ARG AI_TOOL="tensorflow"
ARG BASE_IMAGE="unknown"
ARG BASE_VERSION="unknown"
ARG CUDA_VERSION=""

## Uncomment or include in "docker build --build-arg" for building with CUDA
#ARG CUDA_VERSION="cuda11"

## Uncomment or include in "docker build --build-arg" for building with pyTorch
#ARG AI_TOOL="pytorch"

FROM ${BASE_IMAGE}:${BASE_VERSION}${CUDA_VERSION}
ARG CUDA_VERSION
ARG AI_TOOL
ARG TARGET_VERSION="unknown"
ARG IMAGE_DESCRIPTION="..."
LABEL name="ubuntu-python-${AI_TOOL}-desktop"
LABEL version="${TARGET_VERSION}${CUDA_VERSION}"
LABEL description="$IMAGE_DESCRIPTION"

############## Things done by the root user ##############
USER root
#RUN sed -i 's#http://archive.ubuntu.com/ubuntu/#mirror://mirrors.ubuntu.com/mirrors.txt#' /etc/apt/sources.list;

# libxkbcommon-x11-0, libxcb-icccm4, libxcb-image0, libxcb-keysyms1, libxcb-randr0, libxcb-render-util0 are required by itk-snap
# lxhotkey-plugin-openbox required to fix error opening the global hotkeys configuration window
ENV DEBIAN_FRONTEND=noninteractive
RUN apt update && \
    apt install -y --no-install-recommends \
                software-properties-common curl apache2-utils && \
    apt install -y --no-install-recommends \
                supervisor sudo net-tools zenity xz-utils \
                dbus-x11 x11-utils alsa-utils mesa-utils libgl1-mesa-dri && \
    add-apt-repository ppa:mozillateam/ppa && \
    apt update && \
    apt install -y --no-install-recommends \
                xvfb x11vnc vim-tiny wget less firefox-esr ttf-wqy-zenhei \
                libxkbcommon-x11-0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 && \
    apt install -y --no-install-recommends \
                lxde gtk2-engines-murrine gnome-themes-extra gtk2-engines-pixbuf gtk2-engines-murrine arc-theme xterm lxhotkey-plugin-openbox && \
    rm -rf /var/lib/apt/lists/* && \
    ln -s /usr/bin/firefox-esr /usr/bin/firefox



########## jobman client dependencies installation
# The nodesource's script adds the PPA and do apt update
# RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
#     && apt install -y --no-install-recommends  nodejs git \
#     && rm -rf /var/lib/apt/lists/*

########## itk-snap installation
RUN cd /tmp \
    && curl -L -o itk-snap.tgz 'https://download.sourceforge.net/project/itk-snap/itk-snap/4.4.0/itksnap-4.4.0-20250909-Linux-x86_64.tar.gz' \
    && tar xzf itk-snap.tgz \
    && cp -av ./itksnap-*/* /usr/local/ \
    && rm -rf ./itksnap-*/ itk-snap.tgz

# http://www.nitrc.org/frs/downloadlink.php/13395
# https://sourceforge.net/projects/itk-snap/files/itk-snap/4.0.1/itksnap-4.0.1-20230320-Linux-gcc64.tar.gz/download
# https://netcologne.dl.sourceforge.net/project/itk-snap/itk-snap/4.0.1/itksnap-4.0.1-20230320-Linux-gcc64.tar.gz
# https://sourceforge.net/projects/itk-snap/files/latest/download
# https://download.sourceforge.net/project/itk-snap/itk-snap/4.0.2/itksnap-4.0.2-Linux-gcc64.tar.gz

########## itk-snap (old version) 3.6 installation
RUN cd /tmp \
    && curl -L -o itk-snap.tgz 'https://download.sourceforge.net/project/itk-snap/itk-snap/3.6.0/itksnap-3.6.0-20170401-Linux-x86_64.tar.gz' \
    && tar xzf itk-snap.tgz \
    && cp -av ./itksnap-*/lib/* /usr/local/lib/ \
    && cp -av ./itksnap-*/bin/itksnap /usr/local/bin/itksnap-3.6 \
    && rm -rf ./itksnap-*/ itk-snap.tgz
RUN apt update && \
    apt install -y --no-install-recommends libglu1-mesa && \
    rm -rf /var/lib/apt/lists/*


# tini to fix subreap
ARG TINI_VERSION=v0.18.0
ADD https://github.com/krallin/tini/releases/download/${TINI_VERSION}/tini /bin/tini
RUN chmod +x /bin/tini

COPY rootfs/etc /etc/
COPY rootfs/usr /usr/ 
COPY --chown=ds:ds rootfs/home/ds /home/ds/
RUN chmod +x /home/ds/.init/startup.sh && \
    # chmod +x /home/ds/.local/bin/install-jobman && \
    chmod +x /usr/local/bin/xvfb.sh

EXPOSE 5900

########## SSH service installation
RUN apt update && \
    apt install -y --no-install-recommends openssh-server && \
    apt autoclean -y && \
    apt autoremove -y && \
    rm -rf /var/lib/apt/lists/*
        
COPY configure_sshd.sh /home/ds/.init/configure_sshd.sh
RUN chmod +x /home/ds/.init/configure_sshd.sh

EXPOSE 2222

########## helm installation (required for the script delete-this-desktop)
# RUN cd /tmp \
#     && wget https://get.helm.sh/helm-v3.13.1-linux-amd64.tar.gz -O helm.tgz \
#     && tar xzf helm.tgz \
#     && mv linux-amd64/helm /home/ds/.local/bin/ \
#     && rm -rf helm.tgz linux-amd64

########## install delete-this-desktop
# RUN chmod +x /home/ds/.local/bin/delete-this-desktop /usr/bin/lxde-logout

########## apply the new mime types defined in /usr/share/mime/packages
RUN update-mime-database /usr/share/mime


############### Now change to normal user ################
USER ds:ds
WORKDIR /home/ds

########## jobman client installation
# This is an initial version included in this container image 
# but it can be upgraded later by the init script on container creation if a newer exist in shared repo.
#RUN /home/ds/.local/bin/install-jobman /home/ds/.local/lib
# RUN tar --directory=/home/ds/.local/lib -xzf /home/ds/.local/lib/jobman.tar.gz \
#  && ln -sf ~/.local/lib/jobman/bin/jobman ~/.local/bin/
# Old installation from source code repo:
#   && cd /opt \
#   && git clone -b dev https://github.com/asalic/jobman.git \
#   && cd jobman \
#   && npm install \
#   && npx tsc \
#   && ln -s /opt/jobman/bin/jobman /usr/bin/
#   && cp src/settings.json /home/ds/.jobman/

ENV SUPERVISOR_CONF_FILE=/home/ds/.supervisor/conf.d/supervisord.conf
RUN mkdir -p /home/ds/.supervisor/conf.d/ && \
    cp /etc/supervisor/conf.d/supervisord.conf $SUPERVISOR_CONF_FILE

# default values to environment variables which can be configured
ENV VNC_PASSWORD= \
    PASSWORD= \
    X11VNC_ARGS= \
    OPENBOX_ARGS= \
    RESOLUTION=

########## SSH service default values to environment variables which can be configured
ENV SSH_ENABLE_PASSWORD_AUTH= \
    TCP_FORWARDING= \
    GATEWAY_PORTS= \
    DISABLE_SFTP=
    
#HEALTHCHECK --interval=30s --timeout=5s CMD curl --fail http://127.0.0.1:6079/api/health
ENTRYPOINT ["/home/ds/.init/startup.sh"]

