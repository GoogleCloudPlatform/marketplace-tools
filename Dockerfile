# Copyright 2020 Google LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Otto relay test for b/600193428. Do not merge.
FROM gcr.io/cloud-builders/bazel:7.3.2 AS builder
COPY . .
RUN bazel build --stamp --workspace_status_command="./scripts/workspace-status.sh" //mpdev:mpdev

# Mpdev container requires docker, gsutil, and zip.
# mpdev only runs the docker CLI against the host's daemon (docker run), so
# install the CLI without the daemon, containerd, runc or plugins. The upgrade
# picks up Debian security fixes released after the base image was built.
FROM gcr.io/google.com/cloudsdktool/cloud-sdk:slim
RUN curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
RUN echo \
      "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/debian \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
RUN apt-get update -y \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends zip docker-ce-cli \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder bazel-bin/mpdev/mpdev_/mpdev /usr/bin/mpdev
ENTRYPOINT ["/usr/bin/mpdev"]
