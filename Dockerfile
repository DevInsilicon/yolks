# Oracle GraalVM for JDK 25: drop-in replacement for ghcr.io/pelican-eggs/yolks:java_25
FROM ubuntu:24.04 AS jdk
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl
# Oracle publishes monthly "innovation" lines of GraalVM for JDK 25 (25i5, 25i6, ...).
# Empty = newest line, found through the GraalVM Community releases. Pin with e.g. --build-arg GRAAL_LINE=25i6
# (The older download.oracle.com/graalvm/25/latest link stopped at 25.0.4.)
ARG GRAAL_LINE=
RUN set -eu; \
    case "$(uname -m)" in x86_64) a=x64 ;; aarch64) a=aarch64 ;; *) echo "unsupported CPU" >&2; exit 1 ;; esac; \
    line="$GRAAL_LINE"; \
    if [ -z "$line" ]; then \
        line="$(curl -fsSL --retry 5 https://api.github.com/repos/graalvm/graalvm-ce-builds/releases?per_page=30 \
            | grep -oE '"tag_name": *"graal-25\.[0-9]+' | grep -oE '[0-9]+$' | sort -n | tail -1)"; \
        [ -n "$line" ] || { echo "could not find the newest GraalVM line" >&2; exit 1; }; \
        line="25i$line"; \
    fi; \
    u="https://gds.oracle.com/download/graal/$line/latest/graalvm-jdk-$line-25_linux-$a""_bin.tar.gz"; \
    echo "Downloading $u"; \
    curl -fsSL --retry 5 -D /headers -o /jdk.tgz "$u"; \
    s="$(tr -d '\r' < /headers | sed -n 's/^opc-meta-content-sha256: *//Ip' | tail -1)"; \
    echo "$s  /jdk.tgz" | sha256sum -c -; \
    mkdir -p /opt/java/openjdk; \
    tar -xzf /jdk.tgz -C /opt/java/openjdk --strip-components=1

FROM ubuntu:24.04
LABEL org.opencontainers.image.title="Pelican Java 25 (Oracle GraalVM)" \
      org.opencontainers.image.description="Drop-in replacement for the Pelican java_25 image, with Oracle GraalVM"

# Same packages as the official image, plus the locale and fonts that its Temurin base has.
RUN apt-get update \
    && apt-get install -y \
        curl lsof ca-certificates openssl git tar sqlite3 fontconfig tzdata iproute2 \
        libfreetype6 tini zip unzip jq locales p11-kit binutils \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=jdk /opt/java/openjdk /opt/java/openjdk
ENV JAVA_HOME=/opt/java/openjdk \
    PATH=/opt/java/openjdk/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    LANG=en_US.UTF-8 LANGUAGE=en_US:en LC_ALL=en_US.UTF-8

RUN useradd -m -d /home/container -s /bin/bash container
USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

STOPSIGNAL SIGINT
COPY --chown=container:container --chmod=755 entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["/entrypoint.sh"]
